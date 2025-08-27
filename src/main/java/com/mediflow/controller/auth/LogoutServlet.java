package com.mediflow.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 로그아웃 처리 서블릿
 */
public class LogoutServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        // 세션 무효화
        HttpSession session = req.getSession(false);
        if (session != null) {
            // 사용자 정보 로깅
            String username = (String) session.getAttribute("username");
            String name = (String) session.getAttribute("name");
            String role = (String) session.getAttribute("role");
            
            System.out.println("[LogoutServlet] 로그아웃 시도 - 사용자: " + 
                             (name != null ? name : username) + 
                             " (역할: " + role + ")");
            
            // 세션 무효화
            session.invalidate();
            
            System.out.println("[LogoutServlet] 세션 무효화 완료");
        }
        
        // 새 세션에 로그아웃 메시지 저장
        HttpSession newSession = req.getSession(true);
        newSession.setAttribute("logout_message", "logout");
        
        // 로그인 페이지로 리다이렉트
        String loginUrl = req.getContextPath() + "/login?action=form&message=logout";
        System.out.println("[LogoutServlet] 로그인 페이지로 리다이렉트: " + loginUrl);
        
        resp.sendRedirect(loginUrl);
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // POST 요청도 GET과 동일하게 처리
        doGet(req, resp);
    }
}
