package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import com.mediflow.model.User;
import com.mediflow.util.PasswordUtil;
import com.mediflow.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDao = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = n(req.getParameter("action"));

        switch (action) {
            case "form" -> {
                // (선택) CSRF 토큰 발급 예시
                // String token = Csrf.issue(req);
                // req.setAttribute("CSRF_TOKEN", token);
                req.getRequestDispatcher("/jsp/auth/login.jsp").forward(req, resp);
            }
            case "logout" -> {
                SessionUtil.logout(req);
                resp.sendRedirect(req.getContextPath() + "/?message=로그아웃되었습니다");
            }
            default -> {
                // 기본은 폼으로
                resp.sendRedirect(req.getContextPath() + "/login?action=form");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        // (선택) CSRF 검증
        // if (!Csrf.verify(req)) { forwardError(req, resp, "요청이 안전하지 않습니다."); return; }

        String username = n(req.getParameter("username"));
        String password = n(req.getParameter("password"));

        if (username.isEmpty() || password.isEmpty()) {
            forwardError(req, resp, "아이디 또는 비밀번호가 올바르지 않습니다.", username);
            return;
        }

        User user = userDao.findByUsername(username);

        if (user == null || !PasswordUtil.matches(password, n(user.getPassword()))) {
            forwardError(req, resp, "아이디 또는 비밀번호가 올바르지 않습니다.", username);
            return;
        }

        // (선택) 비활성 사용자 차단
        // if (!user.isActive()) { forwardError(...); return; }

        // 세션 회전(세션 고정 방지) 후 저장
        HttpSession newSession = SessionUtil.rotateSession(req);
        SessionUtil.setLoggedInUser(newSession, user);

        // (선택) 마지막 로그인 시각 갱신 등
        // userDao.touchLastLogin(user.getUserId());

        resp.sendRedirect(req.getContextPath() + "/");
    }

    private void forwardError(HttpServletRequest req, HttpServletResponse resp,
                              String msg, String username)
            throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.setAttribute("username", username);
        req.getRequestDispatcher("/jsp/auth/login.jsp").forward(req, resp);
    }

    private static String n(String s){ return s == null ? "" : s.trim(); }
}
