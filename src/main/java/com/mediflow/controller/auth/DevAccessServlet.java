package com.mediflow.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 개발자용 간편 접근 서블릿
 * 개발/테스트 환경에서 쉽게 접근할 수 있도록 함
 */
public class DevAccessServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        
        String action = req.getParameter("action");
        
        if ("admin".equals(action)) {
            // 관리자 계정 생성 페이지로 리다이렉트
            resp.sendRedirect(req.getContextPath() + "/admin-create?key=MediFlow2024Admin");
        } else if ("login".equals(action)) {
            // 로그인 페이지로 리다이렉트
            resp.sendRedirect(req.getContextPath() + "/login?action=form");
        } else if ("dashboard".equals(action)) {
            // 대시보드로 리다이렉트 (로그인 필요)
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } else if ("test".equals(action)) {
            // 테스트 페이지로 리다이렉트
            resp.sendRedirect(req.getContextPath() + "/test/jsp");
        } else {
            // 개발자 도구 메인 페이지 표시
            showDevTools(req, resp);
        }
    }

    private void showDevTools(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        resp.setContentType("text/html; charset=UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<!DOCTYPE html>");
        html.append("<html lang='ko'>");
        html.append("<head>");
        html.append("<meta charset='UTF-8'>");
        html.append("<title>MediFlow - 개발자 도구</title>");
        html.append("<style>");
        html.append("body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 40px; background: #f5f5f5; }");
        html.append(".container { max-width: 800px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }");
        html.append("h1 { color: #333; text-align: center; margin-bottom: 30px; }");
        html.append(".dev-section { margin: 20px 0; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }");
        html.append(".dev-section h3 { color: #666; margin-top: 0; }");
        html.append(".dev-link { display: inline-block; margin: 10px; padding: 12px 20px; background: #007bff; color: white; text-decoration: none; border-radius: 5px; transition: background 0.3s; }");
        html.append(".dev-link:hover { background: #0056b3; }");
        html.append(".dev-link.danger { background: #dc3545; }");
        html.append(".dev-link.danger:hover { background: #c82333; }");
        html.append(".dev-link.success { background: #28a745; }");
        html.append(".dev-link.success:hover { background: #218838; }");
        html.append(".dev-link.warning { background: #ffc107; color: #212529; }");
        html.append(".dev-link.warning:hover { background: #e0a800; }");
        html.append(".note { background: #fff3cd; border: 1px solid #ffeaa7; padding: 15px; border-radius: 5px; margin: 20px 0; }");
        html.append("</style>");
        html.append("</head>");
        html.append("<body>");
        html.append("<div class='container'>");
        html.append("<h1>🔧 MediFlow 개발자 도구</h1>");
        
        html.append("<div class='dev-section'>");
        html.append("<h3>🚀 계정 관리</h3>");
        html.append("<a href='").append(req.getContextPath()).append("/dev?action=admin' class='dev-link success'>관리자 계정 생성</a>");
        html.append("<a href='").append(req.getContextPath()).append("/dev?action=login' class='dev-link'>로그인</a>");
        html.append("</div>");
        
        html.append("<div class='dev-section'>");
        html.append("<h3>📊 시스템 접근</h3>");
        html.append("<a href='").append(req.getContextPath()).append("/dev?action=dashboard' class='dev-link'>대시보드</a>");
        html.append("<a href='").append(req.getContextPath()).append("/dev?action=test' class='dev-link'>테스트 페이지</a>");
        html.append("</div>");
        
        html.append("<div class='dev-section'>");
        html.append("<h3>🔗 직접 링크</h3>");
        html.append("<a href='").append(req.getContextPath()).append("/admin-create?key=MediFlow2024Admin' class='dev-link warning'>관리자 생성 (직접)</a>");
        html.append("<a href='").append(req.getContextPath()).append("/login?action=form' class='dev-link'>로그인 (직접)</a>");
        html.append("<a href='").append(req.getContextPath()).append("/dashboard' class='dev-link'>대시보드 (직접)</a>");
        html.append("</div>");
        
        html.append("<div class='note'>");
        html.append("<strong>💡 개발 팁:</strong>");
        html.append("<ul>");
        html.append("<li>간단한 URL: <code>/dev?action=admin</code></li>");
        html.append("<li>직접 링크: <code>/admin-create?key=MediFlow2024Admin</code></li>");
        html.append("<li>로그인 후 대시보드 접근 가능</li>");
        html.append("</ul>");
        html.append("</div>");
        
        html.append("<div class='dev-section'>");
        html.append("<h3>📝 현재 상태</h3>");
        html.append("<p><strong>Context Path:</strong> ").append(req.getContextPath()).append("</p>");
        html.append("<p><strong>Server:</strong> Apache Tomcat 10.1.43</p>");
        html.append("<p><strong>Java:</strong> OpenJDK 21</p>");
        html.append("</div>");
        
        html.append("</div>");
        html.append("</body>");
        html.append("</html>");
        
        resp.getWriter().write(html.toString());
    }
} 