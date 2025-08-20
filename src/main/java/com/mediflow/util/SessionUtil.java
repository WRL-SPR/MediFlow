package com.mediflow.util;

import com.mediflow.model.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.util.Arrays;
import java.util.Locale;
import java.util.Objects;

/**
 * 세션 관리 유틸리티 클래스
 * OpenJDK 21 + Jakarta EE 9 최적화 버전
 */
public final class SessionUtil {

    // ===== 세션 키 상수 =====
    private static final String USER_ID     = "userId";
    private static final String USERNAME    = "username";
    private static final String USER_ROLE   = "userRole";
    private static final String EMPLOYEE_ID = "employeeId";
    private static final String IS_LOGGED_IN = "isLoggedIn";

    // 유틸리티 클래스이므로 생성자 private
    private SessionUtil() {
        throw new UnsupportedOperationException("Utility class");
    }

    // ===== 공통 내부 유틸 =====
    private static String normRole(String role) {
        return role == null || role.isBlank() ? "USER" : role.trim().toUpperCase(Locale.ROOT);
    }

    private static String trimOrNull(String s) {
        return (s == null) ? null : s.trim();
    }

    // ===== 상태 조회 =====

    /**
     * 로그인 상태 확인
     * 기존 호환성 유지를 위해 USER_ID 존재 여부로 판정.
     */
    public static boolean isLoggedIn(HttpServletRequest request) {
        if (request == null) return false;
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute(USER_ID) != null;
    }

    /**
     * 사용자 ID 조회 (OpenJDK 21 패턴 매칭)
     */
    public static Long getUserId(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        if (session == null) return null;

        return switch (session.getAttribute(USER_ID)) {
            case Number n -> n.longValue();
            case null    -> null;
            default      -> null;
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
     * 사용자 권한 조회 (항상 대문자 형태로 저장됨)
     */
    public static String getUserRole(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        return session != null ? (String) session.getAttribute(USER_ROLE) : null;
    }

    /**
     * 직원 ID 조회 (OpenJDK 21 패턴 매칭)
     */
    public static Long getEmployeeId(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession session = request.getSession(false);
        if (session == null) return null;

        return switch (session.getAttribute(EMPLOYEE_ID)) {
            case Number n -> n.longValue();
            case null    -> null;
            default      -> null;
        };
    }

    // ===== 설정/수정 =====

    /**
     * 사용자 정보 설정 (로그인 시 사용) — request 기반
     * (기존 메서드 유지: 직접 세션 키값을 지정해서 넣고 싶은 경우)
     */
    public static void setUserInfo(HttpServletRequest request,
                                   Long userId,
                                   String username,
                                   String role,
                                   Long employeeId) {
        if (request == null) return;
        HttpSession session = request.getSession(true);

        session.setAttribute(USER_ID, userId);
        session.setAttribute(USERNAME, trimOrNull(username));
        session.setAttribute(USER_ROLE, normRole(role));
        if (employeeId != null) {
            session.setAttribute(EMPLOYEE_ID, employeeId);
        }
        session.setAttribute(IS_LOGGED_IN, Boolean.TRUE);
    }

    /**
     * 사용자 객체 기반 설정 (LoginServlet 성공 분기에서 호출)
     * NOTE: 세션 회전을 하려면 먼저 {@link #rotateSession(HttpServletRequest)} 호출 후
     *       새 세션을 이 메서드에 전달하세요.
     */
    public static void setLoggedInUser(HttpSession session, User user) {
        if (session == null || user == null) return;

        // User 모델의 표준 접근자 가정: getUserId(), getUsername(), getRole(), getEmployeeId()
        // (필요 시 User 모델에 맞춰 조정)
        Long   userId     = safeLong(user.getUserId());
        String username   = trimOrNull(user.getUsername());
        String normalized = normRole(user.getRole());
        Long   employeeId = safeLong(user.getEmployeeId());

        session.setAttribute(USER_ID, userId);
        session.setAttribute(USERNAME, username);
        session.setAttribute(USER_ROLE, normalized);
        if (employeeId != null) {
            session.setAttribute(EMPLOYEE_ID, employeeId);
        }
        session.setAttribute(IS_LOGGED_IN, Boolean.TRUE);
    }

    private static Long safeLong(Object o) {
        if (o == null) return null;
        if (o instanceof Number n) return n.longValue();
        try {
            return Long.parseLong(o.toString().trim());
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * 세션 회전(rotate): 로그인 직전/직후에 사용하여 세션 고정 공격 방지
     * 사용 예) LoginServlet 성공 직후:
     *   HttpSession newSession = SessionUtil.rotateSession(req);
     *   SessionUtil.setLoggedInUser(newSession, user);
     */
    public static HttpSession rotateSession(HttpServletRequest request) {
        if (request == null) return null;
        HttpSession old = request.getSession(false);
        if (old != null) old.invalidate();
        return request.getSession(true);
    }

    /**
     * 로그아웃 처리 (세션 무효화)
     */
    public static void logout(HttpServletRequest request) {
        if (request == null) return;
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }

    // ===== 권한 =====

    /**
     * 권한 체크: allowedRoles 중 하나라도 일치하면 true
     * 저장 시 대문자로 보관하지만, 방어적으로 비교 시에도 대문자화
     */
    public static boolean hasRole(HttpServletRequest request, String... allowedRoles) {
        String userRole = getUserRole(request);
        if (userRole == null || allowedRoles == null || allowedRoles.length == 0) return false;

        final String role = normRole(userRole);
        return Arrays.stream(allowedRoles)
                .filter(Objects::nonNull)
                .map(SessionUtil::normRole)
                .anyMatch(role::equals);
    }

    public static boolean isAdmin(HttpServletRequest request) {
        return hasRole(request, "ADMIN");
    }

    public static boolean isManager(HttpServletRequest request) {
        return hasRole(request, "ADMIN", "MANAGER");
    }

    public static boolean isStaff(HttpServletRequest request) {
        return hasRole(request, "STAFF");
    }
}
