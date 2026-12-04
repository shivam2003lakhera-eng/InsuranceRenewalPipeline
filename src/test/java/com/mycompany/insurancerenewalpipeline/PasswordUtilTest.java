package com.mycompany.insurancerenewalpipeline;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class PasswordUtilTest {

    @Test
    public void testHashAndVerifySuccess() {
        String password = "SecureAdminPassword!2026";
        String hash = PasswordUtil.hashPassword(password);

        assertNotNull(hash);
        assertTrue(hash.contains(":"), "Hash format must be salt:hash");

        assertTrue(PasswordUtil.verifyPassword(password, hash), "Password should verify against computed hash");
        assertFalse(PasswordUtil.verifyPassword("WrongPassword", hash), "Incorrect password must fail verification");
    }

    @Test
    public void testSaltUniqueness() {
        String password = "StandardPassword123";
        String hash1 = PasswordUtil.hashPassword(password);
        String hash2 = PasswordUtil.hashPassword(password);

        assertNotEquals(hash1, hash2, "Two hashes of the same password must produce different salts");
        assertTrue(PasswordUtil.verifyPassword(password, hash1));
        assertTrue(PasswordUtil.verifyPassword(password, hash2));
    }

    @Test
    public void testLegacyPlaintextFallback() {
        String legacyPlaintext = "2003";
        assertTrue(PasswordUtil.verifyPassword("2003", legacyPlaintext), "Legacy plaintext password should verify correctly for migration");
        assertFalse(PasswordUtil.verifyPassword("9999", legacyPlaintext));
    }

    @Test
    public void testNullAndEmptyInput() {
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hashPassword(null));
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hashPassword(""));
        assertFalse(PasswordUtil.verifyPassword(null, "someHash"));
        assertFalse(PasswordUtil.verifyPassword("pass", null));
    }
}
