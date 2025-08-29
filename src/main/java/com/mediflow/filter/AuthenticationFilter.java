package com.mediflow.filter;

import com.mediflow.util.SessionUtil;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 인증 필터 - 보호된 리소스에 대한 접근 제어
 * 비로그인 사용자는 로그인 페이지로 리다이렉트
 */
public class AuthenticationFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        System.out.println("[AuthenticationFilter] Initialized");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, 
                        FilterChain chain) throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        
        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();
        
        System.out.println("[AuthenticationFilter] Checking: " + requestURI);
        
        // 루트 경로는 별도 처리 (정확히 일치하는 경우만)
        if (requestURI.equals(contextPath) || requestURI.equals(contextPath + "/")) {
            System.out.println("[AuthenticationFilter] Root path, allowing access: " + requestURI);
            chain.doFilter(request, response);
            return;
        }
        
        // 공개 경로들 (인증 불필요)
        String[] publicPaths = {
            "/index.jsp",           // 홈 페이지 JSP
            "/login",               // 로그인
            "/signup",              // 회원가입
            "/css/",                // CSS 파일
            "/js/",                 // JavaScript 파일
            "/images/",             // 이미지 파일
            "/favicon.ico"          // 파비콘
        };
        
        // 공개 경로인지 확인 (더 정확한 매칭)
        String pathAfterContext = requestURI.substring(contextPath.length());
        boolean isPublicPath = false;
        
        for (String publicPath : publicPaths) {
            if (publicPath.endsWith("/")) {
                // 디렉토리 경로인 경우 (예: /css/, /js/)
                if (pathAfterContext.startsWith(publicPath)) {
                    isPublicPath = true;
                    break;
                }
            } else {
                // 정확한 경로 매칭 (예: /login, /signup)
                if (pathAfterContext.equals(publicPath)) {
                    isPublicPath = true;
                    break;
                }
            }
        }
        
        if (isPublicPath) {
            System.out.println("[AuthenticationFilter] Public path, allowing access: " + requestURI);
            chain.doFilter(request, response);
            return;
        }
        
        // 디버깅: 현재 요청 경로와 컨텍스트 경로 출력
        System.out.println("[AuthenticationFilter] Debug - RequestURI: " + requestURI);
        System.out.println("[AuthenticationFilter] Debug - ContextPath: " + contextPath);
        System.out.println("[AuthenticationFilter] Debug - Path after context: " + pathAfterContext);
        
        // 보호된 경로는 로그인 필요 (AJAX 요청은 401 반환)
        if (!SessionUtil.isLoggedIn(httpRequest)) {
            boolean isAjax = "XMLHttpRequest".equals(httpRequest.getHeader("X-Requested-With"));
            System.out.println("[AuthenticationFilter] No authenticated user. AJAX=" + isAjax);
            if (isAjax) {
                httpResponse.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                return;
            } else {
                HttpSession session = httpRequest.getSession(true);
                session.setAttribute("auth_error", "login_required");
                httpResponse.sendRedirect(contextPath + "/login?action=form");
                return;
            }
        }

        // ----- 역할 기반 접근 제어 -----
        String role = SessionUtil.getCurrentUserRole(httpRequest);
        if (role == null) { role = ""; }

        // 경로별 허용 역할 정의 (접두사 기준)
        // 역할 값은 "ADMIN", "MANAGER", "STAFF" 를 가정하며, ADMIN 은 상위 권한으로 모두 접근 가능
        AccessRequirement requirement = resolveAccessRequirement(pathAfterContext);
        if (requirement != null) {
            if (!hasAccess(role, requirement.allowedRoles)) {
                boolean isAjax = "XMLHttpRequest".equals(httpRequest.getHeader("X-Requested-With"));
                System.out.println("[AuthenticationFilter] Access denied. Path=" + pathAfterContext + ", Role=" + role + ", Allowed=" + requirement.allowedRoles);
                if (isAjax) {
                    httpResponse.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    return;
                } else {
                    httpResponse.sendRedirect(contextPath + "/jsp/auth/access-denied.jsp");
                    return;
                }
            }
        }
        
        System.out.println("[AuthenticationFilter] Authenticated user: " + SessionUtil.getUsername(httpRequest));
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        System.out.println("[AuthenticationFilter] Destroyed");
    }

    // ===== Helper types & methods for RBAC =====
    private static class AccessRequirement {
        final Set<String> allowedRoles;
        AccessRequirement(Set<String> allowedRoles) { this.allowedRoles = allowedRoles; }
    }

    private static boolean hasAccess(String userRole, Set<String> allowedRoles) {
        if ("ADMIN".equals(userRole)) return true; // 관리자 상위 권한
        return allowedRoles.contains(userRole);
    }

    private static AccessRequirement resolveAccessRequirement(String path) {
        // 접두사 기준으로 매칭 (우선순위: 더 구체적인 것 먼저 필요시 추가)
        if (path.startsWith("/dashboard")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("STAFF", "MANAGER", "ADMIN")));
        }
        if (path.startsWith("/inventory")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("STAFF", "MANAGER", "ADMIN")));
        }
        if (path.startsWith("/order")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("STAFF", "MANAGER", "ADMIN")));
        }
        if (path.startsWith("/employee") || path.startsWith("/hr")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("MANAGER", "ADMIN")));
        }
        if (path.startsWith("/reports")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("MANAGER", "ADMIN")));
        }
        if (path.startsWith("/admin-create") || path.startsWith("/dev") || path.startsWith("/debug") || path.startsWith("/test")) {
            return new AccessRequirement(new HashSet<>(Arrays.asList("ADMIN")));
        }
        // 그 외는 별도 제한 없음 (기존 필터 매핑 범위 안에서만 동작)
        return null;
    }
}
