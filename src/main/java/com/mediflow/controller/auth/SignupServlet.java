package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.regex.Pattern;
import com.mediflow.util.*;

//... class/annotations/imports 동일

@WebServlet("/signup")
public class SignupServlet extends HttpServlet {
 private static final long serialVersionUID = 1L;
 private final UserDAO userDao = new UserDAO();

 @Override
 protected void doPost(HttpServletRequest req, HttpServletResponse resp)
         throws ServletException, IOException {
     req.setCharacterEncoding("UTF-8");

     String username = t(req.getParameter("username"));
     String password = t(req.getParameter("password"));
     String confirm  = t(req.getParameter("confirm"));

     if (username.isEmpty() || password.isEmpty() || !password.equals(confirm)) {
         req.setAttribute("error", "입력값을 확인하세요.");
         req.getRequestDispatcher("/jsp/auth/signup.jsp").forward(req, resp);
         return;
     }

     if (userDao.existsByUsername(username)) {
         req.setAttribute("error", "이미 사용 중인 아이디입니다.");
         req.getRequestDispatcher("/jsp/auth/signup.jsp").forward(req, resp);
         return;
     }

     // 🔐 저장 포맷 통일
     String encoded = PasswordUtil.encode(password);
     boolean ok = userDao.createUserWithEncodedPassword(username, encoded, "USER");

     if (!ok) {
         req.setAttribute("error", "회원가입 처리 중 오류가 발생했습니다.");
         req.getRequestDispatcher("/jsp/auth/signup.jsp").forward(req, resp);
         return;
     }

     resp.sendRedirect(req.getContextPath() + "/login?action=form&message=가입완료");
 }

 private static String t(String s){ return s == null ? "" : s.trim(); }
}

