package com.mediflow.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * 세션 관리 유틸리티 클래스
 * OpenJDK 21 + Jakarta EE 9 최적화 버전
 */
public final class SessionUtil {
    
    // 세션 키 상수 (OpenJDK 21의 텍스트 블록 활용)
    private static final String USER_ID = "userId";
    private static final String USERNAME = "username";
    private static final String USER_ROLE = "userRole";
    private static final String EMPLOYEE_ID = "employeeId";
    
    // 유틸리티 클래스이므로 생성자 private
    private SessionUtil() {
        throw new UnsupportedOperationException("Utility class");
    }
    
    /**
     * 로그인 상태 확인
     */
    public static boolean isLoggedIn(HttpServletRequest request) {
        if (request == null) return false;
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute(USER_ID) != null;
    }
    
    /**
     * 사용자 ID 조회 (OpenJDK 21 패턴 매칭 활용)
     */
    public static Long getUserId(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        
        return switch (session.getAttribute(USER_ID)) {
            case Number n -> n.longValue();
            case null -> null;
            default -> null;
        };
    }
    
    /**
     * 사용자명 조회
     */
    public static String getUsername(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        return session != null ? (String) session.getAttribute(USERNAME) : null;
    }
    
    /**
     * 사용자 권한 조회
     */
    public static String getUserRole(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        return session != null ? (String) session.getAttribute(USER_ROLE) : null;
    }
    
    /**
     * 직원 ID 조회 (OpenJDK 21 패턴 매칭 활용)
     */
    public static Long getEmployeeId(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        
        return switch (session.getAttribute(EMPLOYEE_ID)) {
            case Number n -> n.longValue();
            case null -> null;
            default -> null;
        };
    }
    
    /**
     * 사용자 정보 설정 (로그인 시 사용)
     */
    public static void setUserInfo(HttpServletRequest request, Long userId, 
                                  String username, String role, Long employeeId) {
        if (request == null) return;
        
        HttpSession session = request.getSession(true);
        session.setAttribute(USER_ID, userId);
        session.setAttribute(USERNAME, username);
        session.setAttribute(USER_ROLE, role);
        if (employeeId != null) {
            session.setAttribute(EMPLOYEE_ID, employeeId);
        }
    }
    
    /**
     * 로그아웃 처리
     */
    public static void logout(HttpServletRequest request) {
        if (request == null) return;
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }
    
    /**
     * 권한 체크 (OpenJDK 21 향상된 스위치 표현식 활용)
     */
    public static boolean hasRole(HttpServletRequest request, String... allowedRoles) {
        String userRole = getUserRole(request);
        if (userRole == null || allowedRoles == null) return false;
        
        return java.util.Arrays.stream(allowedRoles)
                .anyMatch(userRole::equals);
    }
    
    /**
     * 권한별 체크 메서드들
     */
    public static boolean isAdmin(HttpServletRequest request) {
        return "ADMIN".equals(getUserRole(request));
    }
    
    public static boolean isManager(HttpServletRequest request) {
        return hasRole(request, "ADMIN", "MANAGER");
    }
    
    public static boolean isStaff(HttpServletRequest request) {
        return "STAFF".equals(getUserRole(request));
    }
}
