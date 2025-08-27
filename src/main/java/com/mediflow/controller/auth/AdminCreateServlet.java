package com.mediflow.controller.auth;

import com.mediflow.dao.UserDAO;
import com.mediflow.util.PasswordUtil;
import com.mediflow.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

/**
 * 관리자 계정 생성 전용 서블릿
 * 보안을 위해 특정 조건에서만 접근 가능
 */
public class AdminCreateServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDao = new UserDAO();
    
    // 관리자 생성 시 사용할 비밀 키 (실제 운영 시에는 환경변수나 설정 파일에서 관리)
    private static final String ADMIN_SECRET_KEY = "MediFlow2024Admin";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        
        // 보안: 특정 조건에서만 접근 허용
        String secretKey = req.getParameter("key");
        if (!ADMIN_SECRET_KEY.equals(secretKey)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "접근 권한이 없습니다.");
            return;
        }
        
        // CSRF 토큰 발급
        String token = UUID.randomUUID().toString();
        req.getSession().setAttribute("CSRF_TOKEN", token);
        req.setAttribute("CSRF_TOKEN", token);
        
        req.getRequestDispatcher("/jsp/auth/admin-create.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        
        // 보안: 특정 조건에서만 접근 허용
        String secretKey = req.getParameter("key");
        if (!ADMIN_SECRET_KEY.equals(secretKey)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "접근 권한이 없습니다.");
            return;
        }
        
        // CSRF 검증
        String sessionToken = (String) req.getSession().getAttribute("CSRF_TOKEN");
        String requestToken = t(req.getParameter("csrf"));
        
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            forwardError(req, resp, "요청이 안전하지 않습니다.", null);
            return;
        }

        // 모든 필드 수집
        String name = t(req.getParameter("name"));
        String birth = t(req.getParameter("birth"));
        String email = t(req.getParameter("email"));
        String phone = t(req.getParameter("phone"));
        String department = t(req.getParameter("department"));
        String position = t(req.getParameter("position"));
        String username = t(req.getParameter("username"));
        String password = t(req.getParameter("password"));
        String confirm = t(req.getParameter("confirm"));

        System.out.println("[AdminCreateServlet] Admin creation attempt for: " + username + " (" + name + ")");

        // 필수 필드 검증
        if (name.isEmpty() || birth.isEmpty() || email.isEmpty() || 
            phone.isEmpty() || department.isEmpty() || position.isEmpty() ||
            username.isEmpty() || password.isEmpty()) {
            
            forwardError(req, resp, "모든 필드를 입력해주세요.", 
                        createFieldMap(name, birth, email, phone, department, position, username));
            return;
        }

        // 비밀번호 확인
        if (!password.equals(confirm)) {
            forwardError(req, resp, "비밀번호가 일치하지 않습니다.", 
                        createFieldMap(name, birth, email, phone, department, position, username));
            return;
        }

        // 비밀번호 강도 검증
        if (!ValidationUtil.isValidPassword(password)) {
            forwardError(req, resp, "비밀번호는 영문 대소문자, 숫자, 특수문자를 포함하여 8자 이상이어야 합니다.", 
                        createFieldMap(name, birth, email, phone, department, position, username));
            return;
        }

        // 이메일 형식 검증
        if (!ValidationUtil.isValidEmail(email)) {
            forwardError(req, resp, "올바른 이메일 형식을 입력해주세요.", 
                        createFieldMap(name, birth, email, phone, department, position, username));
            return;
        }

        // 중복 확인
        if (userDao.existsByUsername(username)) {
            forwardError(req, resp, "이미 사용 중인 아이디입니다.", 
                        createFieldMap(name, birth, email, phone, department, position, ""));
            return;
        }

        if (userDao.existsByEmail(email)) {
            forwardError(req, resp, "이미 등록된 이메일입니다.", 
                        createFieldMap(name, birth, "", phone, department, position, username));
            return;
        }

        // 관리자 사용자 생성 (역할을 ADMIN으로 설정)
        String encodedPassword = PasswordUtil.encode(password);
        boolean success = userDao.createAdminUser(name, birth, email, phone, 
                                                department, position, username, encodedPassword);

        if (!success) {
            System.out.println("[AdminCreateServlet] Failed to create admin user: " + username);
            forwardError(req, resp, "관리자 계정 생성 중 오류가 발생했습니다.", 
                        createFieldMap(name, birth, email, phone, department, position, username));
            return;
        }

        System.out.println("[AdminCreateServlet] Admin user created successfully: " + username);
        resp.sendRedirect(req.getContextPath() + "/login?action=form&success=Admin account created successfully");
    }

    private void forwardError(HttpServletRequest req, HttpServletResponse resp, 
                             String errorMsg, java.util.Map<String, String> fields) 
            throws ServletException, IOException {
        
        // 새 CSRF 토큰 발급
        String token = UUID.randomUUID().toString();
        req.getSession().setAttribute("CSRF_TOKEN", token);
        req.setAttribute("CSRF_TOKEN", token);
        
        req.setAttribute("error", errorMsg);
        
        if (fields != null) {
            fields.forEach(req::setAttribute);
        }
        
        req.getRequestDispatcher("/jsp/auth/admin-create.jsp").forward(req, resp);
    }

    private java.util.Map<String, String> createFieldMap(String name, String birth, String email, 
                                                         String phone, String department, 
                                                         String position, String username) {
        java.util.Map<String, String> fields = new java.util.HashMap<>();
        fields.put("name", name);
        fields.put("birth", birth);
        fields.put("email", email);
        fields.put("phone", phone);
        fields.put("department", department);
        fields.put("position", position);
        fields.put("username", username);
        return fields;
    }

    private static String t(String s) { 
        return s == null ? "" : s.trim(); 
    }
} 