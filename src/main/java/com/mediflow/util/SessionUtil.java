package com.mediflow.util;

import com.mediflow.model.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public class SessionUtil {
    
    // 로그인 상태 확인 (더 안전한 버전)
    public static boolean isLoggedIn(HttpServletRequest request) {
        if (request == null) return false;
        
        HttpSession session = request.getSession(false);
        if (session == null) return false;
        
        User user = (User) session.getAttribute("user");
        return user != null && user.getUserId() != null;
    }
    
    // 현재 사용자 정보 가져오기 (더 안전한 버전)
    public static User getCurrentUser(HttpServletRequest request) {
        if (request == null) return null;
        
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        
        try {
            User user = (User) session.getAttribute("user");
            if (user != null && user.getUserId() != null) {
                return user;
            }
        } catch (Exception e) {
            System.err.println("[SessionUtil] 세션에서 사용자 정보를 가져오는 중 오류: " + e.getMessage());
        }
        return null;
    }
    
    //  getLoggedInUser 메서드 추가 (기존 코드 호환성)
    public static User getLoggedInUser(HttpServletRequest request) {
        return getCurrentUser(request);
    }
    
    // 현재 사용자 ID 가져오기
    public static Long getCurrentUserId(HttpServletRequest request) {
        User user = getCurrentUser(request);
        return user != null ? user.getUserId() : null;
    }
    
    // 현재 사용자명 가져오기
    public static String getCurrentUsername(HttpServletRequest request) {
        User user = getCurrentUser(request);
        return user != null ? user.getUsername() : null;
    }
    
    // 현재 사용자 역할 가져오기
    public static String getCurrentUserRole(HttpServletRequest request) {
        User user = getCurrentUser(request);
        return user != null ? user.getRole() : null;
    }
    
    // 특정 역할 보유 여부 확인
    public static boolean hasRole(HttpServletRequest request, String role) {
        String currentRole = getCurrentUserRole(request);
        return currentRole != null && currentRole.equals(role);
    }
    
    // 관리자 권한 확인
    public static boolean isAdmin(HttpServletRequest request) {
        return hasRole(request, "ADMIN");
    }
    
    // 매니저 권한 확인
    public static boolean isManager(HttpServletRequest request) {
        return hasRole(request, "MANAGER") || hasRole(request, "ADMIN");
    }
    
    // 세션 무효화
    public static void invalidateSession(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }
    
    // 세션에 사용자 정보 설정
    public static void setUserInSession(HttpServletRequest request, User user) {
        HttpSession session = request.getSession();
        session.setAttribute("user", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("username", user.getUsername());
        session.setAttribute("role", user.getRole());
        session.setAttribute("loginTime", new java.util.Date());
    }
    
    //  기존 코드 호환성을 위한 메서드들 추가
    public static Long getUserId(HttpServletRequest request) {
        return getCurrentUserId(request);
    }
    
    public static String getUsername(HttpServletRequest request) {
        return getCurrentUsername(request);
    }
    
    public static String getUserRole(HttpServletRequest request) {
        return getCurrentUserRole(request);
    }
    
    public static Long getEmployeeId(HttpServletRequest request) {
        User user = getCurrentUser(request);
        return user != null ? user.getEmployeeId() : null;
    }
    
    public static boolean getIsLoggedIn(HttpServletRequest request) {
        return isLoggedIn(request);
    }

    // 기존 코드 호환성을 위한 메서드들 추가
    public static void setLoggedInUser(HttpSession session, User user) {
        if (session != null && user != null) {
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setAttribute("loginTime", new java.util.Date());
        }
    }
    
    public static void logout(HttpServletRequest request) {
        invalidateSession(request);
    }
    
    public static HttpSession rotateSession(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession old = request.getSession(false);
        if (old != null) old.invalidate();
        return request.getSession(true);
    }
}
