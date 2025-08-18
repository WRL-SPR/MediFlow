package com.mediflow.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import com.mediflow.util.SessionUtil;

/**
 * 모든 서블릿의 기본 클래스 (Jakarta EE 9 + OpenJDK 21)
 */
public abstract class BaseServlet extends HttpServlet {
    
    @Override
    protected final void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        processRequest(request, response);
    }
    
    @Override
    protected final void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        processRequest(request, response);
    }
    
    private void processRequest(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 한글 인코딩 설정
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        String action = request.getParameter("action");
        if (action == null) action = "list";
        
        // 권한 체크 (로그인 서블릿은 제외)
        if (!isLoginServlet()) {
            if (!SessionUtil.isLoggedIn(request)) {
                response.sendRedirect(request.getContextPath() + "/login?action=form");
                return;
            }
            
            if (!hasPermission(request)) {
                request.setAttribute("pageTitle", "접근 거부");
                forwardToJSP(request, response, "/jsp/common/access-denied.jsp");
                return;
            }
        }
        
        try {
            // OpenJDK 21 패턴 매칭 활용
            switch (request.getMethod()) {
                case "GET" -> handleGet(request, response, action);
                case "POST" -> handlePost(request, response, action);
                default -> throw new ServletException("지원하지 않는 HTTP 메서드: " + request.getMethod());
            }
        } catch (Exception e) {
            handleError(request, response, e);
        }
    }
    
    /**
     * 로그인 서블릿 여부 확인
     */
    private boolean isLoginServlet() {
        return getClass().getSimpleName().equals("LoginServlet");
    }
    
    /**
     * 에러 처리
     */
    private void handleError(HttpServletRequest request, HttpServletResponse response, Exception e) 
            throws ServletException, IOException {
        
        e.printStackTrace();
        
        String errorMessage = """
            처리 중 오류가 발생했습니다.
            오류 내용: %s
            시간: %s
            """.formatted(e.getMessage(), java.time.LocalDateTime.now());
        
        request.setAttribute("errorMessage", errorMessage);
        request.setAttribute("pageTitle", "시스템 오류");
        forwardToJSP(request, response, "/jsp/common/error.jsp");
    }
    
    // 추상 메서드들
    protected abstract void handleGet(HttpServletRequest request, HttpServletResponse response, String action) 
            throws Exception;
    
    protected abstract void handlePost(HttpServletRequest request, HttpServletResponse response, String action) 
            throws Exception;
    
    // 권한 체크 (기본값: 로그인만 하면 접근 가능)
    protected boolean hasPermission(HttpServletRequest request) {
        return true;
    }
    
    // 유틸리티 메서드들
    protected final void forwardToJSP(HttpServletRequest request, HttpServletResponse response, String jspPath) 
            throws ServletException, IOException {
        request.getRequestDispatcher(jspPath).forward(request, response);
    }
    
    protected final void redirectTo(HttpServletResponse response, String url) throws IOException {
        response.sendRedirect(url);
    }
    
    protected final void setSuccessMessage(HttpServletRequest request, String message) {
        request.getSession().setAttribute("successMessage", message);
    }
    
    protected final void setErrorMessage(HttpServletRequest request, String message) {
        request.getSession().setAttribute("errorMessage", message);
    }
    
    protected final void setPageTitle(HttpServletRequest request, String title) {
        request.setAttribute("pageTitle", title);
    }
}
