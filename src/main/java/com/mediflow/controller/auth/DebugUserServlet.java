package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import com.mediflow.model.User;
import com.mediflow.util.SessionUtil;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

public class DebugUserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String username = req.getParameter("u");
        String action = req.getParameter("action");
        
        System.out.println("[DebugUserServlet] 요청 - username: " + username + ", action: " + action);
        
        resp.setContentType("text/html; charset=UTF-8");
        PrintWriter out = resp.getWriter();
        
        // HTML 시작
        out.println("<!DOCTYPE html>");
        out.println("<html lang='ko'>");
        out.println("<head>");
        out.println("<meta charset='UTF-8'>");
        out.println("<title>MediFlow Debug</title>");
        out.println("<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet'>");
        out.println("<link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>");
        out.println("<style>body { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; }</style>");
        out.println("</head>");
        out.println("<body>");
        out.println("<div class='container mt-4'>");
        out.println("<div class='row justify-content-center'>");
        out.println("<div class='col-md-8'>");
        out.println("<div class='card'>");
        out.println("<div class='card-header bg-dark text-white'>");
        out.println("<h4><i class='fas fa-bug me-2'></i>MediFlow 디버그 도구</h4>");
        out.println("</div>");
        out.println("<div class='card-body'>");
        
        // 요청 정보
        out.println("<h6><i class='fas fa-info-circle me-2'></i>요청 정보</h6>");
        out.println("<ul class='list-group mb-3'>");
        out.println("<li class='list-group-item'>Context Path: <code>" + req.getContextPath() + "</code></li>");
        out.println("<li class='list-group-item'>Request URI: <code>" + req.getRequestURI() + "</code></li>");
        out.println("<li class='list-group-item'>Query String: <code>" + req.getQueryString() + "</code></li>");
        out.println("<li class='list-group-item'>Parameter 'u': <code>" + username + "</code></li>");
        out.println("<li class='list-group-item'>Parameter 'action': <code>" + action + "</code></li>");
        out.println("</ul>");

        if (username != null && !username.trim().isEmpty()) {
            User user = userDAO.findByUsername(username.trim());
            
            if (user == null) {
                out.println("<div class='alert alert-warning'>");
                out.println("<i class='fas fa-user-times me-2'></i><strong>사용자를 찾을 수 없습니다</strong>");
                out.println("<br>입력된 사용자명: " + username);
                out.println("</div>");
            } else {
                out.println("<div class='alert alert-success'>");
                out.println("<i class='fas fa-user-check me-2'></i><strong>사용자 발견!</strong>");
                out.println("</div>");
                
                // 사용자 정보 테이블
                out.println("<h6><i class='fas fa-user me-2'></i>사용자 상세 정보</h6>");
                out.println("<table class='table table-striped'>");
                out.println("<tr><th>사용자 ID</th><td>" + user.getUserId() + "</td></tr>");
                out.println("<tr><th>사용자명</th><td><code>" + user.getUsername() + "</code></td></tr>");
                out.println("<tr><th>이름</th><td>" + user.getName() + "</td></tr>");
                out.println("<tr><th>역할</th><td><span class='badge bg-primary'>" + user.getRole() + "</span></td></tr>");
                out.println("<tr><th>부서</th><td>" + user.getDepartment() + "</td></tr>");
                out.println("<tr><th>직책</th><td>" + user.getPosition() + "</td></tr>");
                out.println("<tr><th>직원 ID</th><td>" + user.getEmployeeId() + "</td></tr>");
                out.println("<tr><th>이메일</th><td>" + user.getEmail() + "</td></tr>");
                out.println("<tr><th>전화번호</th><td>" + user.getPhone() + "</td></tr>");
                out.println("<tr><th>생년월일</th><td>" + user.getBirth() + "</td></tr>");
                out.println("<tr><th>활성 상태</th><td>");
                if (user.isActive()) {
                    out.println("<span class='badge bg-success'>활성</span>");
                } else {
                    out.println("<span class='badge bg-danger'>비활성</span>");
                }
                out.println("</td></tr>");
                out.println("<tr><th>가입일</th><td>" + user.getCreatedDate() + "</td></tr>");
                out.println("<tr><th>마지막 로그인</th><td>" + user.getLastLogin() + "</td></tr>");
                out.println("</table>");
                
                // 세션 생성 기능 및 역할 변경(관리자 전용 디버그)
                out.println("<div class='mt-3'>");
                out.println("<h6><i class='fas fa-key me-2'></i>디버그 액션</h6>");
                out.println("<div class='d-grid gap-2 d-md-block'>");
                out.println("<a href='" + req.getContextPath() + "/debug/user?u=" + username + "&action=login' class='btn btn-success'>");
                out.println("<i class='fas fa-sign-in-alt me-1'></i>이 사용자로 로그인");
                out.println("</a>");
                out.println("<a href='" + req.getContextPath() + "/debug/user?u=" + username + "&action=role&to=MANAGER' class='btn btn-warning ms-2'>");
                out.println("<i class='fas fa-user-tie me-1'></i>역할을 MANAGER로 변경 (ADMIN 전용)");
                out.println("</a>");
                out.println("<a href='" + req.getContextPath() + "/debug/user?u=" + username + "&action=role&to=STAFF' class='btn btn-secondary ms-2'>");
                out.println("<i class='fas fa-user me-1'></i>역할을 STAFF로 변경 (ADMIN 전용)");
                out.println("</a>");
                out.println("<a href='" + req.getContextPath() + "/dashboard' class='btn btn-primary ms-2'>");
                out.println("<i class='fas fa-tachometer-alt me-1'></i>대시보드");
                out.println("</a>");
                out.println("</div>");
                out.println("</div>");
                
                // 로그인 액션 처리
                if ("login".equals(action)) {
                    HttpSession session = req.getSession(true);
                    SessionUtil.setLoggedInUser(session, user);
                    
                    out.println("<div class='alert alert-info mt-3'>");
                    out.println("<i class='fas fa-check-circle me-2'></i>");
                    out.println("<strong>디버그 로그인 완료!</strong> " + user.getName() + "님으로 세션이 생성되었습니다.");
                    out.println("</div>");
                    
                    // JavaScript 자동 리다이렉트
                    out.println("<script>");
                    out.println("setTimeout(function() {");
                    out.println("  window.location.href = '" + req.getContextPath() + "/dashboard';");
                    out.println("}, 2000);");
                    out.println("</script>");
                }
                
                // 역할 변경 액션 (ADMIN 전용)
                if ("role".equals(action)) {
                    HttpSession session = req.getSession(false);
                    if (session == null || session.getAttribute("role") == null ||
                        !"ADMIN".equals(String.valueOf(session.getAttribute("role")))) {
                        resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 역할을 변경할 수 있습니다.");
                        return;
                    }
                    String to = req.getParameter("to");
                    boolean changed = userDAO.updateUserRole(username.trim(), to);
                    out.println("<div class='alert alert-" + (changed ? "success" : "danger") + " mt-3'>");
                    out.println("<i class='fas fa-shield-alt me-2'></i>");
                    out.println(changed ? ("역할이 " + to + "(으)로 변경되었습니다.") : "역할 변경에 실패했습니다.");
                    out.println("</div>");
                }
            }
        } else {
            // 사용법 안내
            out.println("<div class='alert alert-info'>");
            out.println("<h6><i class='fas fa-lightbulb me-2'></i>사용법</h6>");
            out.println("<p><strong>사용자 조회:</strong> <code>/debug/user?u=사용자명</code></p>");
            out.println("<p><strong>디버그 로그인:</strong> <code>/debug/user?u=사용자명&action=login</code></p>");
            out.println("<p><strong>역할 변경(ADMIN):</strong> <code>/debug/user?u=사용자명&action=role&to=MANAGER|STAFF</code></p>");
            out.println("</div>");
            
            // 빠른 테스트 링크
            out.println("<h6><i class='fas fa-rocket me-2'></i>빠른 테스트</h6>");
            out.println("<div class='list-group'>");
            out.println("<a href='" + req.getContextPath() + "/debug/user?u=admin' class='list-group-item list-group-item-action'>");
            out.println("<i class='fas fa-user-shield me-2'></i>관리자 계정 확인");
            out.println("</a>");
            out.println("<a href='" + req.getContextPath() + "/debug/user?u=admin&action=login' class='list-group-item list-group-item-action'>");
            out.println("<i class='fas fa-key me-2'></i>관리자로 즉시 로그인");
            out.println("</a>");
            out.println("</div>");
        }
        
        // 하단 네비게이션
        out.println("<div class='mt-4 text-center'>");
        out.println("<a href='" + req.getContextPath() + "/test' class='btn btn-outline-primary me-2'>");
        out.println("<i class='fas fa-arrow-left me-1'></i>테스트 메뉴");
        out.println("</a>");
        out.println("<a href='" + req.getContextPath() + "/' class='btn btn-outline-secondary'>");
        out.println("<i class='fas fa-home me-1'></i>메인 페이지");
        out.println("</a>");
        out.println("</div>");
        
        out.println("</div></div>");
        out.println("</div></div></div>");
        out.println("</body>");
        out.println("</html>");
    }
}
