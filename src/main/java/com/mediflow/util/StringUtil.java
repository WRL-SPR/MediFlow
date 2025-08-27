package com.mediflow.util;

/**
 * 문자열 처리를 위한 유틸리티 클래스
 */
public class StringUtil {
    
    /**
     * 문자열이 null이거나 빈 문자열인지 확인
     */
    public static boolean isEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }
    
    /**
     * 문자열이 null이거나 빈 문자열이 아닌지 확인
     */
    public static boolean isNotEmpty(String str) {
        return !isEmpty(str);
    }
    
    /**
     * null을 빈 문자열로 변환
     */
    public static String nullToEmpty(String str) {
        return str == null ? "" : str.trim();
    }
    
    /**
     * 빈 문자열을 null로 변환
     */
    public static String emptyToNull(String str) {
        return isEmpty(str) ? null : str;
    }
    
    /**
     * 문자열이 특정 패턴을 포함하는지 확인 (안전한 버전)
     */
    public static boolean contains(String source, String target) {
        if (source == null || target == null) {
            return false;
        }
        return source.contains(target);
    }
    
    /**
     * 문자열이 특정 패턴으로 시작하는지 확인 (안전한 버전)
     */
    public static boolean startsWith(String source, String prefix) {
        if (source == null || prefix == null) {
            return false;
        }
        return source.startsWith(prefix);
    }
    
    /**
     * 문자열이 특정 패턴으로 끝나는지 확인 (안전한 버전)
     */
    public static boolean endsWith(String source, String suffix) {
        if (source == null || suffix == null) {
            return false;
        }
        return source.endsWith(suffix);
    }
    
    /**
     * 문자열을 대문자로 변환 (안전한 버전)
     */
    public static String toUpperCase(String str) {
        return str == null ? null : str.toUpperCase();
    }
    
    /**
     * 문자열을 소문자로 변환 (안전한 버전)
     */
    public static String toLowerCase(String str) {
        return str == null ? null : str.toLowerCase();
    }
    
    /**
     * 문자열 길이 반환 (안전한 버전)
     */
    public static int length(String str) {
        return str == null ? 0 : str.length();
    }
    
    /**
     * 문자열이 숫자인지 확인
     */
    public static boolean isNumeric(String str) {
        if (isEmpty(str)) {
            return false;
        }
        try {
            Double.parseDouble(str);
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }
    
    /**
     * 문자열이 이메일 형식인지 확인
     */
    public static boolean isEmail(String str) {
        if (isEmpty(str)) {
            return false;
        }
        // 간단한 이메일 형식 검증
        return str.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    }
} 