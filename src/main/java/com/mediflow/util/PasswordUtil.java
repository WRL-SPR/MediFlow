package com.mediflow.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 비밀번호 유틸
 * - 지원 포맷:
 *   1) Salt + SHA-256 (Base64)  [신규 권장 / encode()로 저장]
 *   2) MD5 (hex)                [구계정 호환]
 *   3) 평문                      [초기 seed 데이터 대비 최후 호환]
 *
 * 사용법:
 *   // 회원가입/비번변경 저장
 *   String stored = PasswordUtil.encode(rawPassword);
 *
 *   // 로그인 검증
 *   boolean ok = PasswordUtil.matches(rawPassword, storedFromDB);
 */
public final class PasswordUtil {

    private static final String SHA256 = "SHA-256";
    private static final String MD5 = "MD5";
    private static final int SALT_LENGTH = 16;
    private static final SecureRandom RANDOM = new SecureRandom();

    private PasswordUtil() {}

    /* =========================================================
       공개 API
       ========================================================= */

    /** 신규 저장에 사용 (Salt + SHA-256 → Base64) */
    public static String encode(String rawPassword) {
        return hashPasswordWithSalt(rawPassword);
    }

    /**
     * 로그인 검증 (저장 포맷 자동 식별)
     *  1) Base64 디코드 가능하고 길이가 salt(16)+hash(32)이상이면 → Salt+SHA-256 비교
     *  2) 32자 16진수면 → MD5(hex) 비교
     *  3) 그 외 → 평문 비교
     */
    public static boolean matches(String rawPassword, String stored) {
        if (rawPassword == null || stored == null) return false;

        // 1) Salt+SHA-256(Base64)?
        if (looksLikeSaltedBase64(stored)) {
            if (verifyPasswordWithSalt(rawPassword, stored)) return true;
        }

        // 2) MD5(hex)?
        if (stored.length() == 32 && stored.matches("^[0-9a-fA-F]{32}$")) {
            if (verifyPasswordMd5(rawPassword, stored)) return true;
        }

        // 3) 평문 비교 (최후 호환)
        return rawPassword.equals(stored);
    }

    /* =========================================================
       신규 권장 포맷: Salt + SHA-256 (Base64)
       ========================================================= */

    /** Salt+SHA-256(Base64) 생성 */
    public static String hashPasswordWithSalt(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("비밀번호는 비어있을 수 없습니다.");
        }
        try {
            byte[] salt = generateSalt();
            MessageDigest digest = MessageDigest.getInstance(SHA256);
            digest.update(salt);
            byte[] hash = digest.digest(password.getBytes(StandardCharsets.UTF_8));

            byte[] saltPlusHash = new byte[SALT_LENGTH + hash.length];
            System.arraycopy(salt, 0, saltPlusHash, 0, SALT_LENGTH);
            System.arraycopy(hash, 0, saltPlusHash, SALT_LENGTH, hash.length);
            return Base64.getEncoder().encodeToString(saltPlusHash);
        } catch (Exception e) {
            throw new RuntimeException("비밀번호 해시 실패", e);
        }
    }

    /** Salt+SHA-256(Base64) 검증 */
    public static boolean verifyPasswordWithSalt(String inputPassword, String storedBase64) {
        if (inputPassword == null || storedBase64 == null) return false;
        try {
            byte[] saltPlusHash = Base64.getDecoder().decode(storedBase64);
            if (saltPlusHash.length < SALT_LENGTH + 32) return false; // SHA-256 해시 32바이트

            byte[] salt = new byte[SALT_LENGTH];
            System.arraycopy(saltPlusHash, 0, salt, 0, SALT_LENGTH);

            byte[] storedHash = new byte[saltPlusHash.length - SALT_LENGTH];
            System.arraycopy(saltPlusHash, SALT_LENGTH, storedHash, 0, storedHash.length);

            MessageDigest digest = MessageDigest.getInstance(SHA256);
            digest.update(salt);
            byte[] inputHash = digest.digest(inputPassword.getBytes(StandardCharsets.UTF_8));

            return MessageDigest.isEqual(inputHash, storedHash);
        } catch (IllegalArgumentException badBase64) {
            return false; // Base64 아님
        } catch (Exception e) {
            return false;
        }
    }

    /* =========================================================
       구계정 호환: MD5(hex)
       ========================================================= */

    /** MD5(hex) 생성 (구버전 호환용) */
    public static String simpleHash(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("비밀번호는 비어있을 수 없습니다.");
        }
        try {
            MessageDigest md = MessageDigest.getInstance(MD5);
            byte[] hashed = md.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hashed) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("MD5 해시 실패", e);
        }
    }

    /** MD5(hex) 검증 */
    public static boolean verifyPasswordMd5(String inputPassword, String md5Hex) {
        if (inputPassword == null || md5Hex == null) return false;
        try {
            return simpleHash(inputPassword).equalsIgnoreCase(md5Hex);
        } catch (Exception e) {
            return false;
        }
    }

    /* =========================================================
       내부 유틸
       ========================================================= */

    private static boolean looksLikeSaltedBase64(String s) {
        try {
            byte[] dec = Base64.getDecoder().decode(s);
            System.out.println("[PasswordUtil] Base64 디코딩 결과 길이: " + dec.length);
            System.out.println("[PasswordUtil] SALT_LENGTH + 32 = " + (SALT_LENGTH + 32));
            boolean result = dec.length >= SALT_LENGTH + 32; // salt 16 + sha-256 32
            System.out.println("[PasswordUtil] Salt+SHA-256 패턴 여부: " + result);
            return result;
        } catch (IllegalArgumentException e) {
            System.out.println("[PasswordUtil] Base64 디코딩 실패: " + e.getMessage());
            return false;
        }
    }

    private static byte[] generateSalt() {
        byte[] salt = new byte[SALT_LENGTH];
        RANDOM.nextBytes(salt);
        return salt;
    }
}
