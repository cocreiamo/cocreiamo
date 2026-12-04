package cc.coopersoft.keycloak.phone.providers.sender;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import cc.coopersoft.keycloak.phone.providers.exception.MessageSendException;
import java.lang.reflect.Proxy;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.keycloak.Config;
import org.keycloak.models.KeycloakContext;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;

/**
 * The sender against a twin that speaks the openapi.it dialect. It tests what a mock would not:
 * <strong>the wire format</strong> (where the account key goes, what the token scope contains, the
 * shape of the message body) and the behaviour that costs money when wrong: a token minted only
 * once, and discarded when the provider rejects it.
 */
class OpenapiSmsSenderServiceTest {

  @Test
  void mintsTokenWithBasicAuthAndSendsMessageWithBearer() throws Exception {
    try (OpenapiTwin twin = new OpenapiTwin()) {
      senderOver(twin).sendMessage("+393331234567", "your code is 123456");

      List<OpenapiTwin.Heard> heard = twin.heard();
      assertEquals(2, heard.size(), "first the token is minted, then the message is sent");

      OpenapiTwin.Heard mint = heard.get(0);
      assertEquals(
          "/token", mint.path(), "the mint path is /token: /tokens answers 401 in production");
      assertEquals(
          "Basic " + base64("test@example.test:fake-key"),
          mint.authorization(),
          "the account key lives only here, in Basic auth, and never reaches the messages API");
      assertTrue(
          mint.body().contains("\"POST:127.0.0.1:" + port(twin) + "/IT-messages\""),
          "the scope names the same host we talk to, or openapi.it answers \"API not enabled\"");

      OpenapiTwin.Heard send = heard.get(1);
      assertEquals("/IT-messages", send.path());
      assertEquals("Bearer bearer-1", send.authorization());
      assertTrue(send.body().contains("\"sender\":\"Sender\""), "the registered sender");
      assertTrue(send.body().contains("\"recipient\":\"+393331234567\""));
      assertTrue(send.body().contains("your code is 123456"));
    }
  }

  @Test
  void reusesTokenWhileValid() throws Exception {
    try (OpenapiTwin twin = new OpenapiTwin()) {
      OpenapiSmsSenderService sender = senderOver(twin);
      sender.sendMessage("+393331234567", "one");
      sender.sendMessage("+393339876543", "two");

      assertEquals(1, twin.minted(), "one mint per message would double the calls");
      assertEquals(3, twin.heard().size(), "one mint and two messages");
    }
  }

  @Test
  void rejectedTokenIsDiscardedAndNextSendMintsAnother() throws Exception {
    try (OpenapiTwin twin = new OpenapiTwin()) {
      OpenapiSmsSenderService sender = senderOver(twin);
      sender.sendMessage("+393331234567", "one");

      twin.failNextMessageWith(401);
      MessageSendException rejected =
          assertThrows(MessageSendException.class, () -> sender.sendMessage("+393331234567", "two"));
      assertEquals("openapi_token_rejected", rejected.getErrorCode());

      // The point of the test: the next attempt does not reuse the token the provider rejected.
      // Without discarding it, every later send would fail the same way, forever.
      sender.sendMessage("+393331234567", "three");
      assertEquals(2, twin.minted());
      assertEquals("Bearer bearer-2", twin.heard().get(twin.heard().size() - 1).authorization());
    }
  }

  @Test
  void providerRejectionCarriesTheCodeDeclaredInTheBody() throws Exception {
    try (OpenapiTwin twin = new OpenapiTwin()) {
      OpenapiSmsSenderService sender = senderOver(twin);
      twin.failNextMessageWith(400);

      MessageSendException rejected =
          assertThrows(MessageSendException.class, () -> sender.sendMessage("+393331234567", "one"));

      // openapi.it puts the reason in the body, not the status: that is what log readers need.
      assertEquals("429", rejected.getErrorCode());
    }
  }

  @Test
  void tokenWithoutReadableExpiryDoesNotBlockSending() throws Exception {
    try (OpenapiTwin twin = new OpenapiTwin()) {
      twin.silentAboutExpiry();
      OpenapiSmsSenderService sender = senderOver(twin);

      sender.sendMessage("+393331234567", "one");
      sender.sendMessage("+393331234567", "two");

      // Without a declared expiry our own one-hour TTL applies: the second send reuses the token.
      assertEquals(1, twin.minted());
    }
  }

  private static OpenapiSmsSenderService senderOver(OpenapiTwin twin) {
    return new OpenapiSmsSenderService(scope(twin.configuration()), session());
  }

  private static String port(OpenapiTwin twin) {
    return twin.url().substring(twin.url().lastIndexOf(':') + 1);
  }

  private static String base64(String raw) {
    return Base64.getEncoder().encodeToString(raw.getBytes(StandardCharsets.UTF_8));
  }

  /** The configuration in the shape Keycloak delivers it: a map behind an interface. */
  private static Config.Scope scope(Map<String, String> values) {
    return (Config.Scope)
        Proxy.newProxyInstance(
            Config.Scope.class.getClassLoader(),
            new Class<?>[] {Config.Scope.class},
            (proxy, method, args) -> {
              if (method.getName().equals("get") && args != null && args.length >= 1) {
                String found = values.get(String.valueOf(args[0]));
                return found != null ? found : (args.length > 1 ? args[1] : null);
              }
              return null;
            });
  }

  /**
   * The smallest session the base class needs: only the realm name, for the default message. A
   * real one would need a running Keycloak, and what is under test here is the sender's wire
   * format, not Keycloak.
   */
  private static KeycloakSession session() {
    RealmModel realm =
        (RealmModel)
            Proxy.newProxyInstance(
                RealmModel.class.getClassLoader(),
                new Class<?>[] {RealmModel.class},
                (proxy, method, args) ->
                    method.getName().equals("getDisplayName") ? "Example" : null);
    KeycloakContext context =
        (KeycloakContext)
            Proxy.newProxyInstance(
                KeycloakContext.class.getClassLoader(),
                new Class<?>[] {KeycloakContext.class},
                (proxy, method, args) -> method.getName().equals("getRealm") ? realm : null);
    return (KeycloakSession)
        Proxy.newProxyInstance(
            KeycloakSession.class.getClassLoader(),
            new Class<?>[] {KeycloakSession.class},
            (proxy, method, args) -> method.getName().equals("getContext") ? context : null);
  }
}
