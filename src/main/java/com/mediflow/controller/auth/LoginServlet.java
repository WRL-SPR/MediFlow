package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import com.mediflow.model.User;
import com.mediflow.util.PasswordUtil;
import com.mediflow.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDao = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        req.setCharacterEncoding("UTF-8");
        String action = nullToEmpty(req.getParameter("action"));
        String message = nullToEmpty(req.getParameter("message"));
        String error = nullToEmpty(req.getParameter("error"));
        
        System.out.println("[LoginServlet] GET 요청 - action: " + action + ", message: " + message);

        switch (action) {
            case "form" -> {
                // 이미 로그인된 사용자는 대시보드로 리다이렉트
                User loggedInUser = SessionUtil.getLoggedInUser(req);
                if (loggedInUser != null) {
                    System.out.println("[LoginServlet] 이미 로그인된 사용자: " + loggedInUser.getUsername());
                    resp.sendRedirect(req.getContextPath() + "/dashboard");
                    return;
                }
                
                // CSRF 토큰 발급
                String token = UUID.randomUUID().toString();
                req.getSession().setAttribute("CSRF_TOKEN", token);
                req.setAttribute("CSRF_TOKEN", token);
                
                        // 메시지 전달 (메시지 코드를 한글 텍스트로 변환)
        if (!message.isEmpty()) {
            req.setAttribute("message", getMessageText(message));
        }
        if (!error.isEmpty()) {
            req.setAttribute("error", getMessageText(error));
        }
        
        // 회원가입 성공 메시지가 세션에 있으면 전달하고 세션에서 제거
        String signupSuccess = (String) req.getSession().getAttribute("signup_success");
        if (signupSuccess != null) {
            req.setAttribute("success", getMessageText(signupSuccess));
            req.getSession().removeAttribute("signup_success");
        }
        
        // 로그아웃 관련 메시지가 세션에 있으면 전달하고 세션에서 제거
        String logoutSuccess = (String) req.getSession().getAttribute("logout_success");
        if (logoutSuccess != null) {
            req.setAttribute("success", getMessageText(logoutSuccess));
            req.getSession().removeAttribute("logout_success");
        }
        
        String logoutError = (String) req.getSession().getAttribute("logout_error");
        if (logoutError != null) {
            req.setAttribute("error", getMessageText(logoutError));
            req.getSession().removeAttribute("logout_error");
        }
        
        // 대시보드 접근 에러 메시지가 세션에 있으면 전달하고 세션에서 제거
        String dashboardError = (String) req.getSession().getAttribute("dashboard_error");
        if (dashboardError != null) {
            req.setAttribute("error", getMessageText(dashboardError));
            req.getSession().removeAttribute("dashboard_error");
        }
        
        // 인증 필터 에러 메시지가 세션에 있으면 전달하고 세션에서 제거
        String authError = (String) req.getSession().getAttribute("auth_error");
        if (authError != null) {
            req.setAttribute("error", getMessageText(authError));
            req.getSession().removeAttribute("auth_error");
        }

                System.out.println("[LoginServlet] 로그인 폼으로 포워딩, CSRF 토큰: " + token);
                req.getRequestDispatcher("/jsp/auth/login.jsp").forward(req, resp);
            }
            
            case "logout" -> {
                SessionUtil.logout(req);
                resp.sendRedirect(req.getContextPath() + "/?success=logout");
            }
            
            default -> {
                // 기본은 로그인 폼으로
                resp.sendRedirect(req.getContextPath() + "/login?action=form");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        req.setCharacterEncoding("UTF-8");
        System.out.println("[LoginServlet] POST 요청 받음");

        // CSRF 토큰 검증
        String sessionToken = (String) req.getSession().getAttribute("CSRF_TOKEN");
        String requestToken = nullToEmpty(req.getParameter("csrf"));
        
        System.out.println("[LoginServlet] CSRF 검증 - Session: " + sessionToken + ", Request: " + requestToken);
        
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            System.out.println("[LoginServlet] CSRF 토큰 불일치");
            forwardError(req, resp, "요청이 안전하지 않습니다. 페이지를 새로고침 후 다시 시도해주세요.", "");
            return;
        }

        String username = nullToEmpty(req.getParameter("username"));
        String password = nullToEmpty(req.getParameter("password"));
        
        System.out.println("[LoginServlet] 로그인 시도 - 사용자명: " + username);

        // 입력값 검증
        if (username.isEmpty() || password.isEmpty()) {
            System.out.println("[LoginServlet] 필수 입력값 누락");
            forwardError(req, resp, "아이디와 비밀번호를 모두 입력해주세요.", username);
            return;
        }

        // 사용자 조회
        User user = userDao.findByUsername(username);
        if (user == null) {
            System.out.println("[LoginServlet] 사용자를 찾을 수 없음: " + username);
            forwardError(req, resp, "아이디 또는 비밀번호가 올바르지 않습니다.", username);
            return;
        }

        // 비밀번호 검증
        String storedPassword = nullToEmpty(user.getPassword());
        String inputPassword = nullToEmpty(password);
        
        System.out.println("[LoginServlet] 디버깅 - 입력 비밀번호: " + inputPassword);
        System.out.println("[LoginServlet] 디버깅 - 저장된 비밀번호: " + storedPassword);
        System.out.println("[LoginServlet] 디버깅 - 저장된 비밀번호 길이: " + storedPassword.length());
        
        // PasswordUtil.matches() 직접 호출
        boolean passwordMatches = PasswordUtil.matches(inputPassword, storedPassword);
        
        System.out.println("[LoginServlet] 디버깅 - 비밀번호 일치 여부: " + passwordMatches);
        
        if (!passwordMatches) {
            System.out.println("[LoginServlet] 비밀번호 불일치: " + username);
            forwardError(req, resp, "아이디 또는 비밀번호가 올바르지 않습니다.", username);
            return;
        }

        // 계정 활성화 상태 확인
        if (!user.isActive()) {
            System.out.println("[LoginServlet] 비활성화된 계정: " + username);
            forwardError(req, resp, "비활성화된 계정입니다. 관리자에게 문의하세요.", username);
            return;
        }

        // 로그인 성공 처리
        System.out.println("[LoginServlet] 로그인 성공: " + username + " (" + user.getName() + ")");
        
        // 세션 생성 및 사용자 정보 저장
        HttpSession session = req.getSession(true);
        
        // 세션에 사용자 정보 저장 (SessionUtil 사용)
        try {
            SessionUtil.setUserInSession(req, user);
            
            // 추가 세션 정보 저장
            session.setAttribute("name", user.getName());
            session.setAttribute("email", user.getEmail());
            session.setAttribute("department", user.getDepartment());
            session.setAttribute("position", user.getPosition());
            
            System.out.println("[LoginServlet] 세션 정보 저장 완료 - 사용자: " + user.getUsername());
        } catch (Exception e) {
            System.err.println("[LoginServlet] 세션 정보 저장 중 오류: " + e.getMessage());
            // 세션 저장 실패 시에도 로그인은 허용 (기본 정보만으로도 동작 가능)
        }
        
        // 세션 정보 로깅
        System.out.println("[LoginServlet] 세션 정보 저장 완료:");
        System.out.println("  - userId: " + user.getUserId());
        System.out.println("  - username: " + user.getUsername());
        System.out.println("  - name: " + user.getName());
        System.out.println("  - role: " + user.getRole());
        System.out.println("  - email: " + user.getEmail());
        System.out.println("  - department: " + user.getDepartment());
        System.out.println("  - position: " + user.getPosition());
        
        // CSRF 토큰 생성
        String csrfToken = UUID.randomUUID().toString();
        session.setAttribute("CSRF_TOKEN", csrfToken);
        
        // 마지막 로그인 시간 갱신
        userDao.updateLastLogin(user.getUserId());
        
        // 성공 후 리다이렉트
        String redirectUrl = req.getContextPath() + "/dashboard";
        System.out.println("[LoginServlet] 대시보드로 리다이렉트: " + redirectUrl);
        resp.sendRedirect(redirectUrl);
    }

    private void forwardError(HttpServletRequest req, HttpServletResponse resp,
                             String errorMessage, String username)
            throws ServletException, IOException {
        
        // 새 CSRF 토큰 발급
        String token = UUID.randomUUID().toString();
        req.getSession().setAttribute("CSRF_TOKEN", token);
        req.setAttribute("CSRF_TOKEN", token);
        
        // 에러 메시지와 입력값 전달
        req.setAttribute("error", errorMessage);
        req.setAttribute("username", username);
        
        System.out.println("[LoginServlet] 에러로 인한 로그인 폼 포워딩: " + errorMessage);
        req.getRequestDispatcher("/jsp/auth/login.jsp").forward(req, resp);
    }

    private static String nullToEmpty(String str) {
        return str == null ? "" : str.trim();
    }
    
    /**
     * 메시지 코드를 한글 메시지로 변환
     */
    private static String getMessageText(String messageCode) {
        if (messageCode == null) return "";
        
        return switch (messageCode) {
            case "logout" -> "로그아웃되었습니다.";
            case "signup_success" -> "회원가입이 완료되었습니다.";
            case "login_required" -> "로그인이 필요합니다.";
            case "auth_error" -> "인증 오류가 발생했습니다.";
            default -> messageCode;
        };
    }
}
