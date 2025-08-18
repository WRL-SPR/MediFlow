package com.mediflow.util;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 비밀번호 암호화 및 검증 유틸리티
 * MediFlow 프로젝트용 (OpenJDK 21 최적화)
 */
public final class PasswordUtil {
    
    private static final String ALGORITHM = "SHA-256";
    private static final String SIMPLE_ALGORITHM = "MD5";
    private static final String CHARSET = "UTF-8";
    private static final int SALT_LENGTH = 16;
    private static final SecureRandom RANDOM = new SecureRandom();
    
    // 유틸리티 클래스이므로 생성자 private
    private PasswordUtil() {
        throw new UnsupportedOperationException("Utility class");
    }
    
    /**
     * 간단한 MD5 해시 (기존 데이터 호환용)
     * UserDAO에서 호출하는 메서드
     */
    public static String simpleHash(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("비밀번호는 null이거나 비어있을 수 없습니다");
        }
        
        try {
            MessageDigest md = MessageDigest.getInstance(SIMPLE_ALGORITHM);
            byte[] hashedBytes = md.digest(password.getBytes(CHARSET));
            
            StringBuilder sb = new StringBuilder();
            for (byte b : hashedBytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
            
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("MD5 알고리즘을 찾을 수 없습니다", e);
        } catch (Exception e) {
            throw new RuntimeException("비밀번호 해시 실패", e);
        }
    }
    
    /**
     * 기본 MD5 해시 (기존 코드와 호환성 유지)
     */
    public static String hashPassword(String password) {
        return simpleHash(password); // 기존 코드와의 호환성을 위해 simpleHash 호출
    }
    
    /**
     * 비밀번호 검증
     */
    public static boolean verifyPassword(String inputPassword, String hashedPassword) {
        if (inputPassword == null || hashedPassword == null) {
            return false;
        }
        
        try {
            return simpleHash(inputPassword).equals(hashedPassword);
        } catch (Exception e) {
            System.err.println("⚠️ 비밀번호 검증 실패: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 보안 강화된 비밀번호 암호화 (Salt 포함)
     * 새로운 계정 생성 시 권장
     */
    public static String hashPasswordWithSalt(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("비밀번호는 null이거나 비어있을 수 없습니다");
        }
        
        try {
            // Salt 생성
            byte[] salt = generateSalt();
            
            // 비밀번호 + Salt 해시
            MessageDigest digest = MessageDigest.getInstance(ALGORITHM);
            digest.update(salt);
            byte[] hashedBytes = digest.digest(password.getBytes(CHARSET));
            
            // Salt + Hash를 Base64로 인코딩
            byte[] saltAndHash = new byte[SALT_LENGTH + hashedBytes.length];
            System.arraycopy(salt, 0, saltAndHash, 0, SALT_LENGTH);
            System.arraycopy(hashedBytes, 0, saltAndHash, SALT_LENGTH, hashedBytes.length);
            
            return Base64.getEncoder().encodeToString(saltAndHash);
            
        } catch (Exception e) {
            throw new RuntimeException("비밀번호 암호화 실패", e);
        }
    }
    
    /**
     * Salt 포함 비밀번호 검증
     */
    public static boolean verifyPasswordWithSalt(String inputPassword, String hashedPassword) {
        if (inputPassword == null || hashedPassword == null) {
            return false;
        }
        
        try {
            // Base64 디코딩
            byte[] saltAndHash = Base64.getDecoder().decode(hashedPassword);
            
            // Salt 추출
            byte[] salt = new byte[SALT_LENGTH];
            System.arraycopy(saltAndHash, 0, salt, 0, SALT_LENGTH);
            
            // 입력 비밀번호 해시
            MessageDigest digest = MessageDigest.getInstance(ALGORITHM);
            digest.update(salt);
            byte[] inputHashedBytes = digest.digest(inputPassword.getBytes(CHARSET));
            
            // 저장된 해시 추출
            byte[] storedHash = new byte[saltAndHash.length - SALT_LENGTH];
            System.arraycopy(saltAndHash, SALT_LENGTH, storedHash, 0, storedHash.length);
            
            // 해시 비교
            return MessageDigest.isEqual(inputHashedBytes, storedHash);
            
        } catch (Exception e) {
            System.err.println("⚠️ 비밀번호 검증 실패: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 임시 비밀번호 생성
     */
    public static String generateTempPassword(int length) {
        if (length < 4 || length > 20) {
            throw new IllegalArgumentException("비밀번호 길이는 4-20자 사이여야 합니다");
        }
        
        String upperCase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        String lowerCase = "abcdefghijklmnopqrstuvwxyz";
        String numbers = "0123456789";
        String specialChars = "!@#$%^&*";
        String allChars = upperCase + lowerCase + numbers + specialChars;
        
        StringBuilder password = new StringBuilder();
        
        // 각 종류별로 최소 1개씩 포함
        password.append(upperCase.charAt(RANDOM.nextInt(upperCase.length())));
        password.append(lowerCase.charAt(RANDOM.nextInt(lowerCase.length())));
        password.append(numbers.charAt(RANDOM.nextInt(numbers.length())));
        password.append(specialChars.charAt(RANDOM.nextInt(specialChars.length())));
        
        // 나머지 자리 랜덤 생성
        for (int i = 4; i < length; i++) {
            password.append(allChars.charAt(RANDOM.nextInt(allChars.length())));
        }
        
        // 문자 순서 섞기
        return shuffleString(password.toString());
    }
    
    /**
     * Salt 생성
     */
    private static byte[] generateSalt() {
        byte[] salt = new byte[SALT_LENGTH];
        RANDOM.nextBytes(salt);
        return salt;
    }
    
    /**
     * 문자열 섞기
     */
    private static String shuffleString(String input) {
        char[] chars = input.toCharArray();
        for (int i = chars.length - 1; i > 0; i--) {
            int j = RANDOM.nextInt(i + 1);
            char temp = chars[i];
            chars[i] = chars[j];
            chars[j] = temp;
        }
        return new String(chars);
    }
    
    /**
     * 비밀번호 강도 검사
     */
    public static PasswordStrength checkPasswordStrength(String password) {
        if (password == null || password.length() < 4) {
            return PasswordStrength.VERY_WEAK;
        }
        
        int score = 0;
        
        // 길이 체크
        if (password.length() >= 8) score += 2;
        else if (password.length() >= 6) score += 1;
        
        // 문자 종류 체크
        if (password.matches(".*[a-z].*")) score += 1; // 소문자
        if (password.matches(".*[A-Z].*")) score += 1; // 대문자
        if (password.matches(".*[0-9].*")) score += 1; // 숫자
        if (password.matches(".*[!@#$%^&*()].*")) score += 1; // 특수문자
        
        return switch (score) {
            case 0, 1, 2 -> PasswordStrength.VERY_WEAK;
            case 3, 4 -> PasswordStrength.WEAK;
            case 5 -> PasswordStrength.MEDIUM;
            case 6 -> PasswordStrength.STRONG;
            default -> PasswordStrength.VERY_STRONG;
        };
    }
    
    /**
     * 비밀번호 강도 열거형
     */
    public enum PasswordStrength {
        VERY_WEAK("매우 약함", "#dc3545"),
        WEAK("약함", "#fd7e14"), 
        MEDIUM("보통", "#ffc107"),
        STRONG("강함", "#20c997"),
        VERY_STRONG("매우 강함", "#198754");
        
        private final String description;
        private final String color;
        
        PasswordStrength(String description, String color) {
            this.description = description;
            this.color = color;
        }
        
        public String getDescription() { return description; }
        public String getColor() { return color; }
    }
    
    /**
     * 테스트용 메서드 (개발 환경에서만 사용)
     */
    public static void main(String[] args) {
        // 테스트 비밀번호
        String testPassword = "admin123";
        
        System.out.println("=== MediFlow PasswordUtil 테스트 ===");
        System.out.println("원본 비밀번호: " + testPassword);
        
        // 간단한 해시
        String simpleHashed = simpleHash(testPassword);
        System.out.println("Simple Hash: " + simpleHashed);
        System.out.println("검증 결과: " + verifyPassword(testPassword, simpleHashed));
        
        // 보안 강화 해시
        String saltHashed = hashPasswordWithSalt(testPassword);
        System.out.println("Salt Hash: " + saltHashed);
        System.out.println("Salt 검증: " + verifyPasswordWithSalt(testPassword, saltHashed));
        
        // 임시 비밀번호 생성
        String tempPassword = generateTempPassword(8);
        System.out.println("임시 비밀번호: " + tempPassword);
        
        // 비밀번호 강도 체크
        PasswordStrength strength = checkPasswordStrength(testPassword);
        System.out.println("비밀번호 강도: " + strength.getDescription());
        
        System.out.println("================================");
    }
}
