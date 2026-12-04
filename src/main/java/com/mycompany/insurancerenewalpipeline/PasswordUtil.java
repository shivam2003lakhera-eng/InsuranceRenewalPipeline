package com.mycompany.insurancerenewalpipeline;

import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Arrays;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * Secure password hashing utility implementing PBKDF2WithHmacSHA256
 * with a cryptographically secure random salt.
 *
 * Stored format: salt_hex:hash_hex
 */
public class PasswordUtil {

    private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int ITERATIONS = 65536;
    private static final int KEY_LENGTH = 256;
    private static final int SALT_LENGTH = 16;
    private static final int HASH_LENGTH = KEY_LENGTH / 8;

    private static final SecureRandom RANDOM = new SecureRandom();

    private PasswordUtil() {
        // Utility class
    }

    /**
     * Hashes a plaintext password using a randomly generated salt.
     *
     * @param password Plaintext password
     * @return Formatted string salt_hex:hash_hex
     */
    public static String hashPassword(String password) {

        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException(
                    "Password cannot be null or empty"
            );
        }

        byte[] salt = new byte[SALT_LENGTH];
        RANDOM.nextBytes(salt);

        byte[] hash = pbkdf2(
                password.toCharArray(),
                salt,
                ITERATIONS,
                KEY_LENGTH
        );

        return toHex(salt) + ":" + toHex(hash);
    }

    /**
     * Verifies a plaintext password against a stored hash.
     * Supports legacy plaintext entries for migration.
     *
     * @param password Plaintext password
     * @param storedHash Stored salt:hash string
     * @return true if the password matches
     */
    public static boolean verifyPassword(
            String password,
            String storedHash
    ) {

        if (password == null || storedHash == null
                || storedHash.isEmpty()) {
            return false;
        }

        // PBKDF2 format: saltHex:hashHex
        if (storedHash.contains(":")) {

            String[] parts = storedHash.split(":", -1);

            if (parts.length != 2
                    || parts[0].length() != SALT_LENGTH * 2
                    || parts[1].length() != HASH_LENGTH * 2) {
                return false;
            }

            try {
                byte[] salt = fromHex(parts[0]);
                byte[] expectedHash = fromHex(parts[1]);

                byte[] computedHash = pbkdf2(
                        password.toCharArray(),
                        salt,
                        ITERATIONS,
                        KEY_LENGTH
                );

                return slowEquals(expectedHash, computedHash);

            } catch (IllegalArgumentException e) {
                return false;
            }
        }

        // Legacy plaintext fallback for migration only.
        return password.equals(storedHash);
    }

    private static byte[] pbkdf2(
            char[] password,
            byte[] salt,
            int iterations,
            int keyLength
    ) {

        PBEKeySpec spec = new PBEKeySpec(
                password,
                salt,
                iterations,
                keyLength
        );

        try {
            SecretKeyFactory factory =
                    SecretKeyFactory.getInstance(ALGORITHM);

            return factory.generateSecret(spec).getEncoded();

        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new IllegalStateException(
                    "PBKDF2 algorithm unavailable",
                    e
            );
        } finally {
            spec.clearPassword();
            Arrays.fill(password, '\0');
        }
    }

    /**
     * Constant-time comparison for equal-length byte arrays.
     */
    private static boolean slowEquals(byte[] a, byte[] b) {

        if (a == null || b == null || a.length != b.length) {
            return false;
        }

        int diff = 0;

        for (int i = 0; i < a.length; i++) {
            diff |= a[i] ^ b[i];
        }

        return diff == 0;
    }

    private static String toHex(byte[] array) {

        StringBuilder sb = new StringBuilder(array.length * 2);

        for (byte b : array) {
            sb.append(String.format("%02x", b & 0xff));
        }

        return sb.toString();
    }

    private static byte[] fromHex(String hex) {

        if (hex == null || hex.length() % 2 != 0) {
            throw new IllegalArgumentException("Invalid hexadecimal value");
        }

        byte[] data = new byte[hex.length() / 2];

        for (int i = 0; i < hex.length(); i += 2) {

            int high = Character.digit(hex.charAt(i), 16);
            int low = Character.digit(hex.charAt(i + 1), 16);

            if (high < 0 || low < 0) {
                throw new IllegalArgumentException("Invalid hexadecimal value");
            }

            data[i / 2] = (byte) ((high << 4) + low);
        }

        return data;
    }
}