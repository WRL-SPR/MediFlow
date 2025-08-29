package com.mediflow.util;

import java.util.regex.Pattern;

public class ValidationUtil {
    
    private static final Pattern EMAIL_PATTERN = Pattern.compile(
        "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );
    
    private static final Pattern PASSWORD_PATTERN = Pattern.compile(
        "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$"
    );
    
    private static final Pattern EMPLOYEE_NO_PATTERN = Pattern.compile(
        "^EMP\\d{4}$"
    );

    public static boolean isValidEmail(String email) {
        return email != null && EMAIL_PATTERN.matcher(email).matches();
    }

    public static boolean isValidPassword(String password) {
        return password != null && PASSWORD_PATTERN.matcher(password).matches();
    }

    public static boolean isValidPhone(String phone) {
        if (phone == null) return false;
        // 한국 휴대폰 번호 패턴 (010-xxxx-xxxx)
        Pattern phonePattern = Pattern.compile("^010-\\d{4}-\\d{4}$");
        return phonePattern.matcher(phone).matches();
    }

    public static boolean isValidBirth(String birth) {
        if (birth == null) return false;
        // YYYY-MM-DD 형식 검증
        Pattern birthPattern = Pattern.compile("^\\d{4}-\\d{2}-\\d{2}$");
        return birthPattern.matcher(birth).matches();
    }
    
    /**
     * 사번 형식 검증 (EMP + 4자리 숫자)
     */
    public static boolean isValidEmployeeNo(String empNo) {
        return empNo != null && EMPLOYEE_NO_PATTERN.matcher(empNo).matches();
    }
    
    /**
     * 문자열이 null이거나 빈 문자열인지 확인
     */
    public static boolean isEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }
    
    /**
     * 문자열이 null이 아니고 빈 문자열이 아닌지 확인
     */
    public static boolean isNotEmpty(String str) {
        return !isEmpty(str);
    }
}
