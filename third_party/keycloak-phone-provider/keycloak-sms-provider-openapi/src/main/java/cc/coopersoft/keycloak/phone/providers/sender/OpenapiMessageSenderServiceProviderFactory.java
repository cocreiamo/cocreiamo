package cc.coopersoft.keycloak.phone.providers.sender;

import cc.coopersoft.keycloak.phone.providers.spi.MessageSenderService;
import cc.coopersoft.keycloak.phone.providers.spi.MessageSenderServiceProviderFactory;
import java.util.List;
import org.keycloak.Config.Scope;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.KeycloakSessionFactory;

/**
 * SMS sender for Italy through openapi.it. A realm selects it by its id, {@code openapi}; its
 * configuration comes from Keycloak: five values, only one of which is a secret.
 *
 * <p><strong>The configuration is checked here, in {@code init}, not in the provider.</strong> A
 * factory is created at startup, a provider on the first request that needs it: checking there
 * would mean discovering a typo in an option name when the first user signs up, at night. Here
 * Keycloak refuses to start instead, and whoever made the mistake sees it immediately.
 *
 * <p><strong>How to configure it, verified live on Keycloak 26.5.5</strong>, because three things
 * can go wrong and none of them produces an error that says so:
 *
 * <ol>
 *   <li><strong>the SPI is named {@code messageSenderService}</strong>, not "phone..." like the
 *       hosting project: the option is {@code --spi-message-sender-service--openapi--...}. A wrong
 *       SPI name raises no error; the option is silently ignored and the sender ends up without
 *       configuration;
 *   <li><strong>properties are written in kebab-case and arrive in camelCase</strong>: {@code
 *       base-url} on the command line is {@code config.get("baseUrl")} here. Writing {@code
 *       baseUrl} in the option does not arrive;
 *   <li><strong>separators are two dashes</strong>, two underscores as an environment variable.
 *       Keycloak still accepts the old single-dash format but warns that it <em>does not treat it
 *       as a build option</em>, which is the silent way of not working.
 * </ol>
 *
 * <p>The check below exists to make all three loud.
 */
public class OpenapiMessageSenderServiceProviderFactory implements MessageSenderServiceProviderFactory {

  /** The five values without which no SMS can be sent, as {@code Config.Scope} names them. */
  private static final List<String> REQUIRED =
      List.of("baseUrl", "oauthUrl", "email", "apiKey", "sender");

  private Scope config;

  @Override
  public MessageSenderService create(KeycloakSession session) {
    return new OpenapiSmsSenderService(config, session);
  }

  @Override
  public void init(Scope config) {
    this.config = config;
    for (String key : REQUIRED) {
      String value = config.get(key);
      if (value == null || value.isBlank()) {
        throw new IllegalStateException(
            "the openapi.it SMS sender requires the configuration '"
                + key
                + "', which is missing: --spi-message-sender-service--openapi--"
                + kebab(key));
      }
    }
  }

  /** {@code baseUrl} is written {@code base-url} on the command line: the error message says so. */
  private static String kebab(String key) {
    return key.replaceAll("([a-z])([A-Z])", "$1-$2").toLowerCase();
  }

  @Override
  public void postInit(KeycloakSessionFactory keycloakSessionFactory) {}

  @Override
  public void close() {}

  @Override
  public String getId() {
    return "openapi";
  }
}
