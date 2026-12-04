package cc.coopersoft.keycloak.phone.providers.sender;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.InputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * A twin of openapi.it that <strong>speaks its dialect, copied</strong> from real responses of
 * 2026-09-21: {@code POST /token} with a flat response ({@code token}, {@code expire} in seconds,
 * {@code success}), the {@code data} envelope only around messages, and {@code code} in the body of
 * a messages API error. The previous version spoke {@code /tokens} and {@code data.token}: every
 * test was green while the provider answered 401. It uses the JDK HTTP server, so the project gains
 * no dependency.
 *
 * <p>A mock would only say that the code calls the expected methods; a twin says that the code
 * speaks the right language, which is the difference between a green test and an SMS that leaves.
 */
final class OpenapiTwin implements AutoCloseable {

  /** Every request received, in order: what the tests assert on. */
  record Heard(String path, String authorization, String body) {}

  private final HttpServer server;
  private final List<Heard> heard = new ArrayList<>();
  private final AtomicInteger minted = new AtomicInteger();

  /** Outcome of the next message: 0 means success, otherwise the status to answer with. */
  private volatile int nextMessageStatus = 0;

  /** Value of {@code expire}, in seconds; {@code null} means "not declared", which happens. */
  private volatile Long expire = 4070908800L;

  OpenapiTwin() throws IOException {
    server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
    server.createContext("/token", this::token);
    server.createContext("/IT-messages", this::messages);
    server.start();
  }

  String url() {
    return "http://127.0.0.1:" + server.getAddress().getPort();
  }

  List<Heard> heard() {
    return List.copyOf(heard);
  }

  int minted() {
    return minted.get();
  }

  void failNextMessageWith(int status) {
    nextMessageStatus = status;
  }

  void silentAboutExpiry() {
    expire = null;
  }

  private void token(HttpExchange exchange) throws IOException {
    record(exchange);
    int number = minted.incrementAndGet();
    String expiry = expire == null ? "" : ",\"expire\":" + expire;
    reply(
        exchange,
        200,
        "{\"scopes\":[\"POST:sms.openapi.com/IT-messages\"]"
            + expiry
            + ",\"token\":\"bearer-"
            + number
            + "\",\"success\":true,\"message\":\"\",\"error\":null}");
  }

  private void messages(HttpExchange exchange) throws IOException {
    record(exchange);
    int status = nextMessageStatus;
    nextMessageStatus = 0;
    if (status == 0) {
      reply(exchange, 200, "{\"data\":{\"id\":\"msg-1\"}}");
      return;
    }
    reply(exchange, status, "{\"code\":429,\"message\":\"Too Many Requests\"}");
  }

  private void record(HttpExchange exchange) throws IOException {
    String body;
    try (InputStream stream = exchange.getRequestBody()) {
      body = new String(stream.readAllBytes(), StandardCharsets.UTF_8);
    }
    heard.add(
        new Heard(
            exchange.getRequestURI().getPath(),
            exchange.getRequestHeaders().getFirst("authorization"),
            body));
  }

  private static void reply(HttpExchange exchange, int status, String body) throws IOException {
    byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
    exchange.getResponseHeaders().add("content-type", "application/json");
    exchange.sendResponseHeaders(status, bytes.length);
    exchange.getResponseBody().write(bytes);
    exchange.close();
  }

  /** Configuration pointing at the twin, in the shape {@code Config.Scope} returns. */
  Map<String, String> configuration() {
    return Map.of(
        "baseUrl", url(),
        "oauthUrl", url(),
        "email", "test@example.test",
        "apiKey", "fake-key",
        "sender", "Sender");
  }

  @Override
  public void close() {
    server.stop(0);
  }
}
