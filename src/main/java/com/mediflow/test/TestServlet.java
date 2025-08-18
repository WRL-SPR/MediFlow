package com.mediflow.test;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import com.mediflow.util.DBUtil;
import com.mediflow.util.PasswordUtil;

/**
 * MediFlow 시스템 테스트 서블릿
 */
@WebServlet("/test")
public class TestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        // HTML 시작
        out.println("""
            <!DOCTYPE html>
            <html lang="ko">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>MediFlow 시스템 테스트</title>
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
                <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
                <style>
                    .test-success { color: #28a745; }
                    .test-fail { color: #dc3545; }
                    .test-info { color: #17a2b8; }
                </style>
            </head>
            <body class="bg-light">
            <div class="container mt-4">
                <div class="row justify-content-center">
                    <div class="col-md-10">
                        <div class="card">
                            <div class="card-header bg-primary text-white">
                                <h3><i class="fas fa-heartbeat me-2"></i>MediFlow 시스템 테스트</h3>
                            </div>
                            <div class="card-body">
            """);
        
        // 환경 정보 출력
        out.println("<h4><i class='fas fa-server me-2'></i>시스템 환경 정보</h4>");
        out.println("<div class='row mb-4'>");
        
        out.println("<div class='col-md-6'>");
        out.println("<table class='table table-sm'>");
        out.println("<tr><th>Java 버전</th><td class='test-info'>" + System.getProperty("java.version") + "</td></tr>");
        out.println("<tr><th>Java 벤더</th><td>" + System.getProperty("java.vendor") + "</td></tr>");
        out.println("<tr><th>운영체제</th><td>" + System.getProperty("os.name") + " " + System.getProperty("os.version") + "</td></tr>");
        out.println("<tr><th>서버 정보</th><td>" + getServletContext().getServerInfo() + "</td></tr>");
        out.println("</table>");
        out.println("</div>");
        
        out.println("<div class='col-md-6'>");
        out.println("<table class='table table-sm'>");
        out.println("<tr><th>컨텍스트 경로</th><td>" + request.getContextPath() + "</td></tr>");
        out.println("<tr><th>서버 포트</th><td>" + request.getServerPort() + "</td></tr>");
        out.println("<tr><th>인코딩</th><td>" + request.getCharacterEncoding() + "</td></tr>");
        out.println("<tr><th>현재 시간</th><td>" + new java.util.Date() + "</td></tr>");
        out.println("</table>");
        out.println("</div>");
        
        out.println("</div>");
        
        // 테스트 결과 섹션
        out.println("<h4><i class='fas fa-check-circle me-2'></i>테스트 결과</h4>");
        
        // 1. 데이터베이스 연결 테스트
        out.println("<div class='alert alert-light border'>");
        out.println("<strong>1. 데이터베이스 연결 테스트</strong><br>");
        try {
            boolean dbTest = DBUtil.testConnection();
            if (dbTest) {
                out.println("<i class='fas fa-check-circle test-success'></i> DB 연결 성공");
            } else {
                out.println("<i class='fas fa-times-circle test-fail'></i> DB 연결 실패");
            }
        } catch (Exception e) {
            out.println("<i class='fas fa-times-circle test-fail'></i> DB 연결 오류: " + e.getMessage());
        }
        out.println("</div>");
        
        // 2. 비밀번호 유틸리티 테스트
        out.println("<div class='alert alert-light border'>");
        out.println("<strong>2. 비밀번호 유틸리티 테스트</strong><br>");
        try {
            String testPassword = "admin123";
            String hashedPassword = PasswordUtil.simpleHash(testPassword);
            boolean verifyResult = PasswordUtil.verifyPassword(testPassword, hashedPassword);
            
            out.println("<i class='fas fa-check-circle test-success'></i> 비밀번호 해시: " + hashedPassword + "<br>");
            out.println("<i class='fas fa-" + (verifyResult ? "check" : "times") + "-circle " + 
                       (verifyResult ? "test-success" : "test-fail") + "'></i> 비밀번호 검증: " + 
                       (verifyResult ? "성공" : "실패"));
        } catch (Exception e) {
            out.println("<i class='fas fa-times-circle test-fail'></i> 비밀번호 테스트 오류: " + e.getMessage());
        }
        out.println("</div>");
        
        // 3. 세션 테스트
        out.println("<div class='alert alert-light border'>");
        out.println("<strong>3. 세션 테스트</strong><br>");
        try {
            out.println("<i class='fas fa-info-circle test-info'></i> 세션 ID: " + request.getSession().getId() + "<br>");
            out.println("<i class='fas fa-info-circle test-info'></i> 세션 생성 시간: " + new java.util.Date(request.getSession().getCreationTime()) + "<br>");
            out.println("<i class='fas fa-check-circle test-success'></i> 세션 정상 작동");
        } catch (Exception e) {
            out.println("<i class='fas fa-times-circle test-fail'></i> 세션 테스트 오류: " + e.getMessage());
        }
        out.println("</div>");
        
        // 4. JSP/JSTL 테스트
        out.println("<div class='alert alert-light border'>");
        out.println("<strong>4. JSP/JSTL 테스트</strong><br>");
        out.println("<a href='" + request.getContextPath() + "/jsp-test' class='btn btn-sm btn-outline-primary'>");
        out.println("<i class='fas fa-external-link-alt me-1'></i>JSP 테스트 페이지로 이동");
        out.println("</a>");
        out.println("</div>");
        
        // 빠른 링크
        out.println("<h4><i class='fas fa-link me-2'></i>빠른 테스트 링크</h4>");
        out.println("<div class='d-flex gap-2 flex-wrap'>");
        out.println("<a href='" + request.getContextPath() + "/' class='btn btn-primary'><i class='fas fa-home me-1'></i>메인 페이지</a>");
        out.println("<a href='" + request.getContextPath() + "/login?action=form' class='btn btn-success'><i class='fas fa-sign-in-alt me-1'></i>로그인</a>");
        out.println("<a href='" + request.getContextPath() + "/dashboard' class='btn btn-info'><i class='fas fa-tachometer-alt me-1'></i>대시보드</a>");
        out.println("<a href='" + request.getContextPath() + "/db-test' class='btn btn-warning'><i class='fas fa-database me-1'></i>DB 상세 테스트</a>");
        out.println("</div>");
        
        // HTML 종료
        out.println("""
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
            </body>
            </html>
            """);
    }
}
