package cc.coopersoft.keycloak.phone.providers.spi.impl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import cc.coopersoft.keycloak.phone.providers.jpa.TokenCode;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.Test;

/**
 * Two valid codes for the same number are a state the model allows: two requests overlapping while
 * the first SMS is being sent save one each. Verification used to ask for "the" ongoing code and
 * failed with NonUniqueResultException (observed on staging, 2026-09-25).
 */
class OngoingCodesTest {

  private static TokenCode code(String id, String value, long createdAt) {
    TokenCode token = new TokenCode();
    token.setId(id);
    token.setCode(value);
    token.setCreatedAt(new Date(createdAt));
    return token;
  }

  @Test
  void noOngoingCodeIsEmptyNotAnError() {
    assertTrue(OngoingCodes.newest(List.of()).isEmpty());
    assertTrue(OngoingCodes.matching(List.of(), "123456").isEmpty());
  }

  @Test
  void withTwoOngoingCodesTheNewestIsTheOngoingOne() {
    List<TokenCode> both = List.of(code("a", "111111", 1_000), code("b", "222222", 5_000));

    assertEquals("b", OngoingCodes.newest(both).orElseThrow().getId());
  }

  @Test
  void withTwoOngoingCodesEitherIsValidBecauseBothReachedThePhone() {
    List<TokenCode> both = List.of(code("a", "111111", 1_000), code("b", "222222", 5_000));

    assertEquals("a", OngoingCodes.matching(both, "111111").orElseThrow().getId());
    assertEquals("b", OngoingCodes.matching(both, "222222").orElseThrow().getId());
  }

  @Test
  void codeNobodyReceivedIsNotValid() {
    List<TokenCode> both = List.of(code("a", "111111", 1_000), code("b", "222222", 5_000));

    assertTrue(OngoingCodes.matching(both, "333333").isEmpty());
    assertTrue(OngoingCodes.matching(both, null).isEmpty());
  }
}
