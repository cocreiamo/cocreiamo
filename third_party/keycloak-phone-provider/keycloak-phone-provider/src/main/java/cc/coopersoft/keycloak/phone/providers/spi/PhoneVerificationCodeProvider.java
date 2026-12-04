package cc.coopersoft.keycloak.phone.providers.spi;

import cc.coopersoft.keycloak.phone.providers.constants.TokenCodeType;
import cc.coopersoft.keycloak.phone.providers.representations.TokenCodeRepresentation;
import org.keycloak.models.UserModel;
import org.keycloak.provider.Provider;

public interface PhoneVerificationCodeProvider extends Provider {

    /** The newest ongoing code, or null: tells whether a process exists, not which code is valid. */
    TokenCodeRepresentation ongoingProcess(String phoneNumber, TokenCodeType tokenCodeType);

    /** The ongoing code equal to {@code code}, or null: a number's ongoing codes are a set. */
    TokenCodeRepresentation ongoingProcess(String phoneNumber, TokenCodeType tokenCodeType, String code);

    /**
     * Serializes the processes of the same number until the end of the transaction: a later
     * request sees the code of the earlier one instead of sending a second.
     */
    void serializeProcess(String phoneNumber, TokenCodeType tokenCodeType);

    boolean isAbusing(String phoneNumber, TokenCodeType tokenCodeType,String sourceAddr ,int sourceHourMaximum,int targetHourMaximum);

    void persistCode(TokenCodeRepresentation tokenCode, TokenCodeType tokenCodeType, int tokenExpiresIn);

    void validateCode(UserModel user, String phoneNumber, String code);

    void validateCode(UserModel user, String phoneNumber, String code, TokenCodeType tokenCodeType);

    void validateProcess(String tokenCodeId, UserModel user);

    //void cleanUpAction(UserModel user, boolean isOTP);

    void tokenValidated(UserModel user, String phoneNumber, String tokenCodeId, boolean isOTP);
}
