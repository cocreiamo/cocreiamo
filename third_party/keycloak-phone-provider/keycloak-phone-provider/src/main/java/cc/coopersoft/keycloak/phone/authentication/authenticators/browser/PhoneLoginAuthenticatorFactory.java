package cc.coopersoft.keycloak.phone.authentication.authenticators.browser;

import java.util.List;
import org.keycloak.Config;
import org.keycloak.authentication.Authenticator;
import org.keycloak.authentication.AuthenticatorFactory;
import org.keycloak.models.AuthenticationExecutionModel.Requirement;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.KeycloakSessionFactory;
import org.keycloak.provider.ProviderConfigProperty;

/** Browser sign-in with the phone number only: two pages, no password. */
public class PhoneLoginAuthenticatorFactory implements AuthenticatorFactory {

  public static final String PROVIDER_ID = "phone-login-authenticator";

  private static final PhoneLoginAuthenticator SINGLETON = new PhoneLoginAuthenticator();

  /**
   * {@code ALTERNATIVE} because it coexists with the other ways in: users with a passkey or a
   * valid cookie do not go through here. {@code REQUIRED} would make it the only way.
   */
  private static final Requirement[] REQUIREMENTS = {
    Requirement.REQUIRED, Requirement.ALTERNATIVE, Requirement.DISABLED
  };

  @Override
  public String getId() {
    return PROVIDER_ID;
  }

  @Override
  public String getDisplayType() {
    return "Phone Login";
  }

  @Override
  public String getHelpText() {
    return "Sign in with the phone number only: asks for the number, sends a code, and creates the"
        + " user if it does not exist yet.";
  }

  @Override
  public String getReferenceCategory() {
    return "phone";
  }

  @Override
  public boolean isConfigurable() {
    return false;
  }

  @Override
  public Requirement[] getRequirementChoices() {
    return REQUIREMENTS;
  }

  @Override
  public boolean isUserSetupAllowed() {
    return false;
  }

  @Override
  public List<ProviderConfigProperty> getConfigProperties() {
    return List.of();
  }

  @Override
  public Authenticator create(KeycloakSession session) {
    return SINGLETON;
  }

  @Override
  public void init(Config.Scope config) {}

  @Override
  public void postInit(KeycloakSessionFactory factory) {}

  @Override
  public void close() {}
}
