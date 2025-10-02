package com.mediflow.filter;

import com.mediflow.util.SessionUtil;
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
            "/admin-create",        // 관리자 계정 생성
            "/dev",                 // 개발자 도구
            "/debug",               // 디버그 도구
            "/test",                // 테스트 도구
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
        
        // 보호된 경로는 로그인 필요
        HttpSession session = httpRequest.getSession(false);
        System.out.println("[AuthenticationFilter] Session exists: " + (session != null));
        if (session != null) {
            System.out.println("[AuthenticationFilter] Session ID: " + session.getId());
            System.out.println("[AuthenticationFilter] User in session: " + session.getAttribute("user"));
        }
        
        if (!SessionUtil.isLoggedIn(httpRequest)) {
            System.out.println("[AuthenticationFilter] No authenticated user, redirecting to login");
            session = httpRequest.getSession(true);
            session.setAttribute("auth_error", "login_required");
            httpResponse.sendRedirect(contextPath + "/login?action=form");
            return;
        }
        
        System.out.println("[AuthenticationFilter] Authenticated user: " + SessionUtil.getUsername(httpRequest));
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        System.out.println("[AuthenticationFilter] Destroyed");
    }
}
