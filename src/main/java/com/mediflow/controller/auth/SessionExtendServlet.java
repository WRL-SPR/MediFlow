package com.mediflow.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

/** 로그인 세션을 연장하는 AJAX 엔드포인트 (Bootstrap 모달과 연동) */
@WebServlet("/auth/keepalive")
public class SessionExtendServlet extends HttpServlet {
    private static final int EXTEND_MINUTES = 1; // 테스트용 연장 시간(분)

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"status\":\"fail\",\"message\":\"세션이 만료되었습니다. 다시 로그인하세요.\"}");
            return;
        }

        // 유휴 시간 갱신
        session.setMaxInactiveInterval(EXTEND_MINUTES * 60);
        out.print("{\"status\":\"ok\",\"extendMinutes\":" + EXTEND_MINUTES + "}");
    }
}
