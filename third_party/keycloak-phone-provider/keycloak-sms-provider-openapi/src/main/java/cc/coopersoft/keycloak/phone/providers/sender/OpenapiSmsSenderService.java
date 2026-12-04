package cc.coopersoft.keycloak.phone.providers.sender;

import cc.coopersoft.keycloak.phone.providers.exception.MessageSendException;
import cc.coopersoft.keycloak.phone.providers.spi.FullSmsSenderAbstractService;
import com.fasterxml.jackson.databind.JsonNode;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import org.jboss.logging.Logger;
import org.keycloak.Config;
import org.keycloak.models.KeycloakSession;
import org.keycloak.util.JsonSerialization;

/**
 * SMS sender for Italian numbers through openapi.it.
 *
 * <p>Authentication takes <strong>two steps</strong>, and that matters: the account key is never
 * sent to the messages API; it is used, with Basic auth, to mint a Bearer token that expires. The
 * token scope must name <strong>the same host</strong> the messages are then sent to: asking the
 * test host for the production scope answers "API not enabled".
 *
 * <p><strong>The wire format is the one the provider actually speaks, measured on 2026-09-21
 * against {@code oauth.openapi.it} and {@code sms.openapi.com}.</strong> Before that it was not:
 * the token was minted on {@code /tokens} (401 "AuthenticationRequired" in production, because the
 * path is {@code /token}) and a {@code data} envelope was expected around a flat response. The test
 * twin spoke the same wrong dialect, so every test was green: a twin copied from memory tests the
 * memory. The SMS body (sender, recipient, text) was right.
 *
 * <p>The token is kept while it is valid, because minting one per message doubles the calls and
 * the chances of failure. A 401 discards it and lets the send fail: retrying is up to the caller
 * that owns the attempt, not this class.
 */
public class OpenapiSmsSenderService extends FullSmsSenderAbstractService {

  private static final Logger logger = Logger.getLogger(OpenapiSmsSenderService.class);

  /** How early the next token is minted: a token expiring mid-flight is a 401. */
  private static final Duration MARGIN = Duration.ofMinutes(1);

  private static final long TTL_SECONDS = 3600;

  private final HttpClient http =
      HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();

  private final String baseUrl;
  private final String oauthUrl;
  private final String email;
  private final String apiKey;
  private final String sender;

  private String token;
  private Instant tokenExpiresAt;

  public OpenapiSmsSenderService(Config.Scope config, KeycloakSession session) {
    super(session);
    this.baseUrl = trimTrailingSlash(required(config, "baseUrl"));
    this.oauthUrl = trimTrailingSlash(required(config, "oauthUrl"));
    this.email = required(config, "email");
    this.apiKey = required(config, "apiKey");
    this.sender = required(config, "sender");
  }

  @Override
  public void sendMessage(String phoneNumber, String message) throws MessageSendException {
    HttpResponse<String> response = post(token(), phoneNumber, message);
    if (response.statusCode() == 401) {
      // A token can expire between minting and sending: drop it and fail this attempt. Retrying
      // here would hide a provider that no longer answers.
      this.token = null;
      throw new MessageSendException(401, "openapi_token_rejected", "openapi.it rejected the token");
    }
    if (response.statusCode() < 200 || response.statusCode() >= 300) {
      throw new MessageSendException(
          response.statusCode(), codeOf(response.body()), "openapi.it rejected the message");
    }
    logger.debugf("SMS handed to openapi.it for %s", phoneNumber);
  }

  private HttpResponse<String> post(String bearer, String phoneNumber, String message)
      throws MessageSendException {
    String body;
    try {
      body =
          JsonSerialization.writeValueAsString(
              java.util.Map.of("sender", sender, "recipient", phoneNumber, "message", message));
    } catch (Exception cause) {
      throw new MessageSendException(500, "openapi_body_unwritable", cause.getMessage());
    }
    HttpRequest request =
        HttpRequest.newBuilder(URI.create(baseUrl + "/IT-messages"))
            .header("authorization", "Bearer " + bearer)
            .header("content-type", "application/json")
            .timeout(Duration.ofSeconds(20))
            .POST(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8))
            .build();
    return send(request, "openapi_send_failed");
  }

  private String token() throws MessageSendException {
    if (token != null && tokenExpiresAt != null && Instant.now().plus(MARGIN).isBefore(tokenExpiresAt)) {
      return token;
    }
    String credentials =
        Base64.getEncoder()
            .encodeToString((email + ":" + apiKey).getBytes(StandardCharsets.UTF_8));
    String body;
    try {
      body =
          JsonSerialization.writeValueAsString(
              java.util.Map.of(
                  "scopes",
                  // `getAuthority`, not `getHost`: the authority includes the port, matching the
                  // reference client verified against the real API (`new URL(...).host` in
                  // JavaScript is `host:port`). In production there is no port and both forms
                  // coincide, but diverging here would make the twin test a different dialect
                  // from the one the provider hears.
                  java.util.List.of("POST:" + URI.create(baseUrl).getAuthority() + "/IT-messages"),
                  "ttl",
                  TTL_SECONDS));
    } catch (Exception cause) {
      throw new MessageSendException(500, "openapi_body_unwritable", cause.getMessage());
    }
    HttpRequest request =
        HttpRequest.newBuilder(URI.create(oauthUrl + "/token"))
            .header("authorization", "Basic " + credentials)
            .header("content-type", "application/json")
            .timeout(Duration.ofSeconds(20))
            .POST(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8))
            .build();
    HttpResponse<String> response = send(request, "openapi_token_failed");
    if (response.statusCode() < 200 || response.statusCode() >= 300) {
      throw new MessageSendException(
          response.statusCode(), codeOf(response.body()), "openapi.it did not mint a token");
    }
    minted(response.body());
    return token;
  }

  /**
   * The token response is flat: {@code token} and {@code expire}, a UNIX timestamp in seconds,
   * next to {@code success}, {@code message} and {@code error}. The {@code data} envelope belongs
   * to the messages API, not to this one.
   */
  private void minted(String raw) throws MessageSendException {
    JsonNode answer = read(raw);
    String value = answer.path("token").asText(null);
    if (value == null || value.isEmpty()) {
      throw new MessageSendException(502, "openapi_token_missing", "openapi.it answered without a token");
    }
    this.token = value;
    this.tokenExpiresAt = expiry(answer.path("expire"));
  }

  /** Without a readable expiry use our own: minting one token too many beats using a dead one. */
  private static Instant expiry(JsonNode declared) {
    if (declared.isNumber() && declared.asLong() > 0) return Instant.ofEpochSecond(declared.asLong());
    return Instant.now().plusSeconds(TTL_SECONDS);
  }

  /**
   * The code openapi.it puts in the body says what went wrong, not the status. The messages API
   * calls it {@code code}, the token API {@code error}.
   */
  private static String codeOf(String raw) {
    try {
      JsonNode answer = read(raw);
      for (String field : new String[] {"code", "error"}) {
        JsonNode found = answer.path(field);
        if (!found.isMissingNode() && !found.isNull()) return found.asText("openapi_unknown_error");
      }
      return "openapi_unknown_error";
    } catch (MessageSendException ignored) {
      return "openapi_unreadable_error";
    }
  }

  private static JsonNode read(String raw) throws MessageSendException {
    try {
      return JsonSerialization.mapper.readTree(raw == null ? "{}" : raw);
    } catch (Exception cause) {
      throw new MessageSendException(502, "openapi_unreadable", cause.getMessage());
    }
  }

  private HttpResponse<String> send(HttpRequest request, String code) throws MessageSendException {
    try {
      return http.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    } catch (InterruptedException interrupted) {
      Thread.currentThread().interrupt();
      throw new MessageSendException(503, code, "send interrupted");
    } catch (Exception cause) {
      throw new MessageSendException(503, code, "openapi.it is not answering: " + cause.getMessage());
    }
  }

  /**
   * The factory already demanded these values in {@code init}, at startup: here they are only
   * read. The check stays so that, if validation ever moves, this does not fail silently.
   */
  private static String required(Config.Scope config, String key) {
    String value = config.get(key);
    if (value == null || value.isBlank()) {
      throw new IllegalStateException(
          "the openapi.it sender requires the configuration '" + key + "', which is missing");
    }
    return value;
  }

  private static String trimTrailingSlash(String url) {
    return url.endsWith("/") ? url.substring(0, url.length() - 1) : url;
  }

  @Override
  public void close() {}
}
