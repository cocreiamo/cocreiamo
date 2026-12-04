package cc.coopersoft.keycloak.phone.authentication.requiredactions;

import cc.coopersoft.keycloak.phone.Utils;
import cc.coopersoft.keycloak.phone.authentication.forms.SupportPhonePages;
import cc.coopersoft.keycloak.phone.providers.constants.TokenCodeType;
import cc.coopersoft.keycloak.phone.providers.representations.TokenCodeRepresentation;
import cc.coopersoft.keycloak.phone.providers.spi.PhoneProvider;
import cc.coopersoft.keycloak.phone.providers.spi.PhoneVerificationCodeProvider;
import jakarta.ws.rs.ForbiddenException;
import jakarta.ws.rs.core.MultivaluedMap;
import jakarta.ws.rs.core.Response;
import org.jboss.logging.Logger;
import org.keycloak.authentication.InitiatedActionSupport;
import org.keycloak.authentication.RequiredActionContext;
import org.keycloak.authentication.RequiredActionProvider;
import org.keycloak.models.Constants;
import org.keycloak.models.UserModel;
import org.keycloak.services.validation.Validation;

/**
 * <strong>Every user has a verified number, including those who signed in another way.</strong>
 *
 * <p>Users signing in by phone already have one; users coming from a social login, or created
 * through the admin API, do not. The action triggers by itself for anyone without one ({@link
 * #evaluateTriggers}) and skips those who have it: it does not need to be a default action, and it
 * does not show up again once done.
 *
 * <p>Three deliberate differences from the original version of this project:
 *
 * <ul>
 *   <li><strong>The pages are those of the phone login</strong>, server-rendered in two steps. The
 *       original loaded Vue and axios from a CDN, Vue without a version: the login page would have
 *       run whatever library was last published by whoever controls that package.
 *   <li><strong>A number verified by another account is rejected before sending the
 *       code.</strong> The original accepted it and removed it from the other account, which is a
 *       choice about number recycling; ours is that a number is a person, and whoever finds it
 *       taken signs in by phone and links the other login from there.
 *   <li>The code is not written to the log.
 * </ul>
 */
public class UpdatePhoneNumberRequiredAction implements RequiredActionProvider {

  public static final String PROVIDER_ID = "UPDATE_PHONE_NUMBER";

  private static final Logger logger = Logger.getLogger(UpdatePhoneNumberRequiredAction.class);

  private static final String PAGE_NUMBER = "login-phone-number.ftl";
  private static final String PAGE_CODE = "login-phone-code.ftl";

  static final String NOTE_PHONE_NUMBER = "phone-provider.phone.pending";

  @Override
  public InitiatedActionSupport initiatedActionSupport() {
    return InitiatedActionSupport.SUPPORTED;
  }

  @Override
  public void evaluateTriggers(RequiredActionContext context) {
    if (!hasVerifiedPhone(context.getUser())) {
      context.getUser().addRequiredAction(PROVIDER_ID);
    }
  }

  @Override
  public void requiredActionChallenge(RequiredActionContext context) {
    // When the application starts it to change the number, it runs even for users who have one.
    if (hasVerifiedPhone(context.getUser()) && !initiatedByApplication(context)) {
      context.success();
      return;
    }
    context.challenge(numberForm(context, null, null));
  }

  @Override
  public void processAction(RequiredActionContext context) {
    MultivaluedMap<String, String> form = context.getHttpRequest().getDecodedFormParameters();
    String pending = context.getAuthenticationSession().getAuthNote(NOTE_PHONE_NUMBER);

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

  private void askForCode(RequiredActionContext context, String raw) {
    if (Validation.isBlank(raw)) {
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.MISSING.message()));
      return;
    }
    String phoneNumber;
    try {
      phoneNumber = Utils.canonicalizePhoneNumber(context.getSession(), raw);
    } catch (Exception malformed) {
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.NUMBER_INVALID.message()));
      return;
    }

    boolean takenByAnother =
        Utils.findUserByPhone(context.getSession(), context.getRealm(), phoneNumber)
            .filter(other -> !other.getId().equals(context.getUser().getId()))
            .isPresent();
    if (takenByAnother) {
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.EXISTS.message()));
      return;
    }

    int expires;
    try {
      expires =
          context
              .getSession()
              .getProvider(PhoneProvider.class)
              .sendTokenCode(
                  phoneNumber, context.getConnection().getRemoteAddr(), TokenCodeType.VERIFY, null);
    } catch (ForbiddenException abused) {
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.ABUSED.message()));
      return;
    } catch (Exception failed) {
      logger.warn("the verification code could not be sent", failed);
      context.challenge(numberForm(context, raw, SupportPhonePages.Errors.FAIL.message()));
      return;
    }

    context.getAuthenticationSession().setAuthNote(NOTE_PHONE_NUMBER, phoneNumber);
    context.challenge(codeForm(context, phoneNumber, expires, null));
  }

  private void verifyCode(RequiredActionContext context, String phoneNumber, String code) {
    PhoneVerificationCodeProvider codes =
        context.getSession().getProvider(PhoneVerificationCodeProvider.class);
    TokenCodeRepresentation ongoing = codes.ongoingProcess(phoneNumber, TokenCodeType.VERIFY);
    if (ongoing == null) {
      context.getAuthenticationSession().removeAuthNote(NOTE_PHONE_NUMBER);
      context.challenge(
          numberForm(context, phoneNumber, SupportPhonePages.Errors.NO_PROCESS.message()));
      return;
    }
    TokenCodeRepresentation matched =
        Validation.isBlank(code) ? null : codes.ongoingProcess(phoneNumber, TokenCodeType.VERIFY, code);
    if (matched == null) {
      context.challenge(
          codeForm(context, phoneNumber, 0, SupportPhonePages.Errors.NOT_MATCH.message()));
      return;
    }

    codes.tokenValidated(context.getUser(), phoneNumber, matched.getId(), false);
    context.getAuthenticationSession().removeAuthNote(NOTE_PHONE_NUMBER);
    context.success();
  }

  private static boolean hasVerifiedPhone(UserModel user) {
    return !Validation.isBlank(user.getFirstAttribute("phoneNumber"))
        && "true".equals(user.getFirstAttribute("phoneNumberVerified"));
  }

  private static boolean initiatedByApplication(RequiredActionContext context) {
    return PROVIDER_ID.equals(context.getAuthenticationSession().getClientNote(Constants.KC_ACTION));
  }

  private Response numberForm(RequiredActionContext context, String phoneNumber, String error) {
    var form =
        context
            .form()
            .setAttribute(SupportPhonePages.ATTRIBUTE_SUPPORT_PHONE, true)
            .setAttribute(
                SupportPhonePages.ATTEMPTED_PHONE_NUMBER, phoneNumber == null ? "" : phoneNumber);
    if (error != null) {
      form.setError(error);
    }
    return form.createForm(PAGE_NUMBER);
  }

  private Response codeForm(
      RequiredActionContext context, String phoneNumber, int expires, String error) {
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

  @Override
  public void close() {}
}
