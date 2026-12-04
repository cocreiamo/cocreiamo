package cc.coopersoft.keycloak.phone.providers.spi.impl;

import cc.coopersoft.keycloak.phone.providers.jpa.TokenCode;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;

/**
 * <strong>A number's ongoing codes are a set, not a row.</strong> The "is there already a code?"
 * check and the save of the new one sit at the two ends of sending the SMS, in a transaction that
 * closes at the end of the request: two overlapping requests save one code each, and the phone
 * receives both. Asking for "the" ongoing code failed with NonUniqueResultException (observed on
 * staging, 2026-09-25). The choice is explicit here: the newest is the ongoing one, and every code
 * the phone received is valid.
 */
public final class OngoingCodes {

  private OngoingCodes() {}

  public static Optional<TokenCode> newest(List<TokenCode> ongoing) {
    return ongoing.stream().max(Comparator.comparing(TokenCode::getCreatedAt));
  }

  public static Optional<TokenCode> matching(List<TokenCode> ongoing, String code) {
    if (code == null) return Optional.empty();
    byte[] typed = code.getBytes(StandardCharsets.UTF_8);
    return ongoing.stream()
        .filter(token -> MessageDigest.isEqual(token.getCode().getBytes(StandardCharsets.UTF_8), typed))
        .max(Comparator.comparing(TokenCode::getCreatedAt));
  }
}
