package com.mediflow.controller.auth;

import com.mediflow.util.SessionUtil;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

/**
 * 세션 연장을 처리하는 서블릿
 */
@WebServlet("/session")
public class SessionExtendServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        String action = req.getParameter("action");
        
        if ("extend" == null ? false : action.equals("extend")) {
            handleSessionExtend(req, resp);
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 요청입니다.");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doPost(req, resp);
    }
    
    private void handleSessionExtend(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        resp.setContentType("application/json; charset=UTF-8");
        PrintWriter out = resp.getWriter();
        
        try {
            // 현재 세션 가져오기
            HttpSession session = req.getSession(false);
            
            if (session == null) {
                // 세션이 없는 경우
                sendJsonResponse(resp, false, "세션이 존재하지 않습니다.", null);
                return;
            }
            
            // 로그인된 사용자 확인
            User loggedInUser = SessionUtil.getLoggedInUser(req);
            if (loggedInUser == null) {
                // 로그인되지 않은 경우
                sendJsonResponse(resp, false, "로그인되지 않은 사용자입니다.", null);
                return;
            }
            
            // 세션 연장 처리
            session.setMaxInactiveInterval(30 * 60); // 30분으로 연장
            
            // 세션 정보 업데이트
            session.setAttribute("lastActivity", System.currentTimeMillis());
            session.setAttribute("sessionExtended", true);
            
            // 로그 출력
            System.out.println("[SessionExtendServlet] 세션 연장 성공 - User: " + loggedInUser.getUsername() + 
                             ", Session ID: " + session.getId());
            
            // 성공 응답
            Map<String, Object> sessionInfo = new HashMap<>();
            sessionInfo.put("sessionId", session.getId());
            sessionInfo.put("lastActivity", session.getAttribute("lastActivity"));
            sessionInfo.put("maxInactiveInterval", session.getMaxInactiveInterval());
            sessionInfo.put("username", loggedInUser.getUsername());
            
            sendJsonResponse(resp, true, "세션이 성공적으로 연장되었습니다.", sessionInfo);
            
        } catch (Exception e) {
            System.err.println("[SessionExtendServlet] 세션 연장 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            sendJsonResponse(resp, false, "세션 연장 중 오류가 발생했습니다: " + e.getMessage(), null);
        }
    }
    
    private void sendJsonResponse(HttpServletResponse resp, boolean success, String message, Object data) 
            throws IOException {
        
        resp.setStatus(success ? HttpServletResponse.SC_OK : HttpServletResponse.SC_BAD_REQUEST);
        
        Map<String, Object> response = new HashMap<>();
        response.put("success", success);
        response.put("message", message);
        response.put("timestamp", System.currentTimeMillis());
        
        if (data != null) {
            response.put("data", data);
        }
        
        // JSON 응답 생성
        StringBuilder json = new StringBuilder();
        json.append("{");
        json.append("\"success\":").append(success).append(",");
        json.append("\"message\":\"").append(message).append("\",");
        json.append("\"timestamp\":").append(System.currentTimeMillis());
        
        if (data != null) {
            json.append(",\"data\":{");
            if (data instanceof Map) {
                Map<String, Object> dataMap = (Map<String, Object>) data;
                boolean first = true;
                for (Map.Entry<String, Object> entry : dataMap.entrySet()) {
                    if (!first) json.append(",");
                    json.append("\"").append(entry.getKey()).append("\":");
                    
                    if (entry.getValue() instanceof String) {
                        json.append("\"").append(entry.getValue()).append("\"");
                    } else {
                        json.append(entry.getValue());
                    }
                    first = false;
                }
            }
            json.append("}");
        }
        
        json.append("}");
        
        resp.getWriter().write(json.toString());
    }
}
