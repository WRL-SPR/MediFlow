package com.mediflow.util;

import java.util.regex.Pattern;

public class ValidationUtil {
    
    // 이메일 패턴
    private static final Pattern EMAIL_PATTERN = 
        Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    
    // 전화번호 패턴 (한국)
    private static final Pattern PHONE_PATTERN = 
        Pattern.compile("^\\d{2,3}-\\d{3,4}-\\d{4}$");
    
    // 사번 패턴
    private static final Pattern EMP_NO_PATTERN = 
        Pattern.compile("^EMP\\d{3,6}$");
    
    public static boolean isValidEmail(String email) {
        return email != null && EMAIL_PATTERN.matcher(email).matches();
    }
    
    public static boolean isValidPhone(String phone) {
        return phone != null && PHONE_PATTERN.matcher(phone).matches();
    }
    
    public static boolean isValidEmpNo(String empNo) {
        return empNo != null && EMP_NO_PATTERN.matcher(empNo).matches();
    }
    
    public static boolean isEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }
    
    public static boolean isValidLength(String str, int minLength, int maxLength) {
        if (str == null) return false;
        int length = str.trim().length();
        return length >= minLength && length <= maxLength;
    }
    
    
    /**
     * 파일 크기 검증 (바이트 단위)
     */
    public static boolean isValidFileSize(long fileSize, long maxSize) {
        return fileSize > 0 && fileSize <= maxSize;
    }

    /**
     * Base64 이미지 데이터 검증
     */
    public static boolean isValidBase64Image(String base64Data) {
        if (isEmpty(base64Data)) return false;
        
        return base64Data.startsWith("data:image/") && 
               base64Data.contains("base64,");
    }
    
    public static boolean isNumeric(String str) {
        if (str == null) return false;
        try {
            Double.parseDouble(str);
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }
    
    public static String sanitize(String input) {
        if (input == null) return null;
        return input.trim()
                   .replaceAll("<", "&lt;")
                   .replaceAll(">", "&gt;")
                   .replaceAll("\"", "&quot;")
                   .replaceAll("'", "&#x27;");
    }
    
    public static boolean isValidImageExtension(String fileName) {
        if (isEmpty(fileName)) return false;
        
        String extension = fileName.toLowerCase();
        return extension.endsWith(".jpg") || 
               extension.endsWith(".jpeg") || 
               extension.endsWith(".png") || 
               extension.endsWith(".gif");
    }
    
}
