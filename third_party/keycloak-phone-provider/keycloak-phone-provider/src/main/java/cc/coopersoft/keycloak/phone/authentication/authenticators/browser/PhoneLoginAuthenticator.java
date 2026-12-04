package cc.coopersoft.keycloak.phone.authentication.authenticators.browser;

import cc.coopersoft.keycloak.phone.Utils;
import cc.coopersoft.keycloak.phone.authentication.forms.SupportPhonePages;
import cc.coopersoft.keycloak.phone.providers.constants.TokenCodeType;
import cc.coopersoft.keycloak.phone.providers.representations.TokenCodeRepresentation;
import cc.coopersoft.keycloak.phone.providers.spi.PhoneProvider;
import cc.coopersoft.keycloak.phone.providers.spi.PhoneVerificationCodeProvider;
import jakarta.ws.rs.ForbiddenException;
import jakarta.ws.rs.core.MultivaluedMap;
import jakarta.ws.rs.core.Response;
import java.util.Optional;
import org.jboss.logging.Logger;
import org.keycloak.authentication.AuthenticationFlowContext;
import org.keycloak.authentication.AuthenticationFlowError;
import org.keycloak.authentication.Authenticator;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.models.UserModel;
import org.keycloak.protocol.oidc.OIDCLoginProtocol;
import org.keycloak.services.validation.Validation;

/**
 * <strong>Sign in from the browser with the phone number only.</strong>
 *
 * <p>This project already supports three phone flows: phone <em>plus password</em>, SMS as a
 * <em>second</em> factor, and, only through Direct Grant (an API), sign-in with the number alone,
 * creating the user if missing. What was missing is that third flow <strong>from the
 * browser</strong>: ask for a number, send a code, and whoever types it is in. No password to
 * invent, no email to confirm.
 *
 * <p>The underlying logic is not new: it is the one of {@code EverybodyPhoneAuthenticator}, which
 * validates the code, finds the user by number or creates it, and marks the number as verified.
 * Only <strong>where number and code come from</strong> changes (two forms instead of request
 * parameters), and each step is a page.
 *
 * <p><strong>Two steps, not one.</strong> A single page with "number", "send me the code" and
 * "code" would need JavaScript for the intermediate call, and this project's template for that
 * case loads Vue and axios from a CDN. Two server-rendered pages need nothing, work without
 * JavaScript, and do not widen the attack surface of a login page.
 */
public class PhoneLoginAuthenticator implements Authenticator {

  private static final Logger logger = Logger.getLogger(PhoneLoginAuthenticator.class);

  private static final String PAGE_NUMBER = "login-phone-number.ftl";
  private static final String PAGE_CODE = "login-phone-code.ftl";

  /** The number the code was sent to, between the first and the second step. */
  static final String NOTE_PHONE_NUMBER = "phone-provider.phone.number";

  @Override
  public void authenticate(AuthenticationFlowContext context) {
    context.challenge(numberForm(context, null, null));
  }

  @Override
  public void action(AuthenticationFlowContext context) {
    MultivaluedMap<String, String> form = context.getHttpRequest().getDecodedFormParameters();
    String pending = context.getAuthenticationSession().getAuthNote(NOTE_PHONE_NUMBER);

    // "Change number" goes back to the first step and drops the pending number: otherwise a
    // mistyped digit would leave the user waiting for a code that never arrives, and the
    // corrected number would be read as the code of the wrong one. The old number stays in the
    // field, to be corrected rather than retyped.
    if (form.containsKey("changeNumber")) {
      context.getAuthenticationSession().removeAuthNote(NOTE_PHONE_NUMBER);
      context.challenge(numberForm(context, pending, null));
      return;
    }
    if (pending == null) {
      askForCode(context, form.getFirst(SupportPhonePages.FIELD_PHONE_NUMBER));
      return;
    }
    verifyCode(context, pending, form.getFirst(SupportPhonePages.FIELD_VERIFICATION_CODE));
  }

  /** First step: the number arrives, the code is sent, and the code page follows. */
  private void askForCode(AuthenticationFlowContext context, String raw) {
    String phoneNumber;
    try {
      phoneNumber = Utils.canonicalizePhoneNumber(context.getSession(), raw);
    } catch (Exception malformed) {
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.NUMBER_INVALID.message()));
      return;
    }

    PhoneProvider phones = context.getSession().getProvider(PhoneProvider.class);
    int expires;
    try {
      expires =
          phones.sendTokenCode(
              phoneNumber, context.getConnection().getRemoteAddr(), TokenCodeType.AUTH, null);
    } catch (ForbiddenException abused) {
      // The per-number and per-address limits enforced by the provider are the defence that
      // matters: every SMS costs money, and flooding is done precisely because it costs us.
      logger.warnf("too many codes requested for %s", phoneNumber);
      context.challenge(
          numberForm(context, raw, SupportPhonePages.Errors.ABUSED.message()));
      return;
    } catch (Exception failed) {
      logger.warn("the code could not be sent", failed);
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.FAIL.message()));
      return;
    }

    context.getAuthenticationSession().setAuthNote(NOTE_PHONE_NUMBER, phoneNumber);
    context.challenge(codeForm(context, phoneNumber, expires, null));
  }

  /** Second step: if the code matches, the user exists or is created now. */
  private void verifyCode(AuthenticationFlowContext context, String phoneNumber, String code) {
    if (Validation.isBlank(code)) {
      context.failureChallenge(
          AuthenticationFlowError.INVALID_CREDENTIALS,
          codeForm(context, phoneNumber, 0, SupportPhonePages.Errors.NOT_MATCH.message()));
      return;
    }

    PhoneVerificationCodeProvider codes =
        context.getSession().getProvider(PhoneVerificationCodeProvider.class);
    TokenCodeRepresentation ongoing = codes.ongoingProcess(phoneNumber, TokenCodeType.AUTH);
    if (ongoing == null) {
      // Expired or already used: back to the number, because a missing code cannot be corrected.
      context.getAuthenticationSession().removeAuthNote(NOTE_PHONE_NUMBER);
      context.failureChallenge(
          AuthenticationFlowError.EXPIRED_CODE,
          numberForm(context, phoneNumber, SupportPhonePages.Errors.NO_PROCESS.message()));
      return;
    }
    TokenCodeRepresentation matched = codes.ongoingProcess(phoneNumber, TokenCodeType.AUTH, code);
    if (matched == null) {
      // Answer with a failure challenge instead of throwing: the wrong attempt must still be
      // counted, and an error page allows a retry without sending another SMS.
      context.failureChallenge(
          AuthenticationFlowError.INVALID_CREDENTIALS,
          codeForm(context, phoneNumber, 0, SupportPhonePages.Errors.NOT_MATCH.message()));
      return;
    }

    Optional<UserModel> found =
        Utils.findUserByPhone(context.getSession(), context.getRealm(), phoneNumber);
    UserModel user = found.orElseGet(() -> createUser(context, phoneNumber));
    if (user == null) {
      return;
    }

    context.setUser(user);
    codes.tokenValidated(user, phoneNumber, matched.getId(), false);
    context.getAuthenticationSession().removeAuthNote(NOTE_PHONE_NUMBER);
    context.success();
  }

  /**
   * First-time users are created here, with the number as username. If that username already
   * belongs to someone else (a user created another way), the conflict is reported, not bypassed.
   */
  private UserModel createUser(AuthenticationFlowContext context, String phoneNumber) {
    KeycloakSession session = context.getSession();
    RealmModel realm = context.getRealm();
    if (session.users().getUserByUsername(realm, phoneNumber) != null) {
      context.failureChallenge(
          AuthenticationFlowError.USER_CONFLICT,
          codeForm(context, phoneNumber, 0, SupportPhonePages.Errors.EXISTS.message()));
      return null;
    }
    UserModel created = session.users().addUser(realm, phoneNumber);
    created.setEnabled(true);
    context.getAuthenticationSession().setClientNote(OIDCLoginProtocol.LOGIN_HINT_PARAM, phoneNumber);
    return created;
  }

  private Response numberForm(AuthenticationFlowContext context, String phoneNumber, String error) {
    var form =
        context
            .form()
            .setAttribute(SupportPhonePages.ATTRIBUTE_SUPPORT_PHONE, true)
            .setAttribute(SupportPhonePages.ATTEMPTED_PHONE_NUMBER, phoneNumber == null ? "" : phoneNumber);
    if (error != null) {
      form.setError(error);
    }
    return form.createForm(PAGE_NUMBER);
  }

  private Response codeForm(
      AuthenticationFlowContext context, String phoneNumber, int expires, String error) {
    var form =
        context
            .form()
            .setAttribute(SupportPhonePages.ATTRIBUTE_SUPPORT_PHONE, true)
            .setAttribute(SupportPhonePages.ATTEMPTED_PHONE_NUMBER, phoneNumber)
            .setAttribute("expires", expires);
    if (error != null) {
      form.setError(error);
    }
    return form.createForm(PAGE_CODE);
  }

  /** Users signing in here may not exist yet: requiring one would make the flow impossible. */
  @Override
  public boolean requiresUser() {
    return false;
  }

  @Override
  public boolean configuredFor(KeycloakSession session, RealmModel realm, UserModel user) {
    return true;
  }

  @Override
  public void setRequiredActions(KeycloakSession session, RealmModel realm, UserModel user) {}

  @Override
  public void close() {}
}
