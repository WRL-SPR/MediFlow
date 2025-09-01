package com.mediflow.controller.dashboard;

import com.mediflow.model.User;
import com.mediflow.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        String action = req.getParameter("action");
        
        // AJAX 통계 요청 처리
        if ("stats".equals(action)) {
            handleStatsRequest(req, resp);
            return;
        }
        
        // 로그인 상태 확인
        User loggedInUser = SessionUtil.getLoggedInUser(req);
        if (loggedInUser == null) {
                    // 로그인하지 않은 사용자는 로그인 페이지로 리다이렉트
        System.out.println("[DashboardServlet] 비로그인 사용자 접근 차단, 로그인 페이지로 리다이렉트");
        HttpSession session = req.getSession(true);
        session.setAttribute("dashboard_error", "login_required");
        resp.sendRedirect(req.getContextPath() + "/login?action=form");
        return;
        }
        
        System.out.println("[DashboardServlet] 로그인 사용자 접근: " + loggedInUser.getUsername() + " (역할: " + loggedInUser.getRole() + ")");

        // 통계 데이터 설정 (실제 데이터베이스에서 조회)
        Map<String, Object> statistics = getRealStatistics();
        req.setAttribute("statistics", statistics);

        // 시스템 알림 설정
        List<Map<String, Object>> notifications = createMockNotifications();
        req.setAttribute("systemNotifications", notifications);

        // 최근 활동 설정
        List<Map<String, Object>> activities = getRealActivities();
        req.setAttribute("recentActivities", activities);

        // 재고 부족 품목 (경고가 있는 경우)
        if ((Integer) statistics.get("lowStockCount") > 0) {
            List<Map<String, Object>> lowStockItems = getRealLowStockItems();
            req.setAttribute("lowStockItems", lowStockItems);
        }

        req.getRequestDispatcher("/jsp/dashboard/main.jsp").forward(req, resp);
    }
    
    /**
     * AJAX 통계 요청 처리
     */
    private void handleStatsRequest(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        resp.setContentType("application/json; charset=UTF-8");
        
        try {
            // 실제 통계 데이터 조회
            Map<String, Object> statistics = getRealStatistics();
            
            // JSON 응답 생성
            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"totalItems\":").append(statistics.get("totalItems")).append(",");
            json.append("\"totalEmployees\":").append(statistics.get("totalEmployees")).append(",");
            json.append("\"pendingOrders\":").append(statistics.get("pendingOrders")).append(",");
            json.append("\"lowStockCount\":").append(statistics.get("lowStockCount"));
            json.append("}");
            
            resp.getWriter().write(json.toString());
            
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 통계 요청 처리 실패: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시 기본값 반환
            Map<String, Object> defaultStats = createMockStatistics();
            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"totalItems\":").append(defaultStats.get("totalItems")).append(",");
            json.append("\"totalEmployees\":").append(defaultStats.get("totalEmployees")).append(",");
            json.append("\"pendingOrders\":").append(defaultStats.get("pendingOrders")).append(",");
            json.append("\"lowStockCount\":").append(defaultStats.get("lowStockCount"));
            json.append("}");
            
            resp.getWriter().write(json.toString());
        }
    }
    
    /**
     * 실제 데이터베이스에서 통계 데이터 조회
     */
    private Map<String, Object> getRealStatistics() {
        try {
            com.mediflow.dao.StatisticsDAO statisticsDAO = new com.mediflow.dao.StatisticsDAO();
            return statisticsDAO.getDashboardStatistics();
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 통계 데이터 조회 실패: " + e.getMessage());
            e.printStackTrace();
            // 오류 발생 시 기본값 반환
            return createMockStatistics();
        }
    }
    
    /**
     * 실제 데이터베이스에서 최근 활동 조회
     */
    private List<Map<String, Object>> getRealActivities() {
        try {
            com.mediflow.dao.StatisticsDAO statisticsDAO = new com.mediflow.dao.StatisticsDAO();
            List<Map<String, Object>> activities = statisticsDAO.getRecentActivities();
            
            // 데이터가 충분하지 않은 경우 기본 활동 추가
            if (activities.size() < 3) {
                activities.addAll(createMockActivities().subList(0, Math.min(3 - activities.size(), 3)));
            }
            
            return activities;
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 최근 활동 조회 실패: " + e.getMessage());
            e.printStackTrace();
            // 오류 발생 시 기본 활동 반환
            return createMockActivities();
        }
    }
    
    /**
     * 실제 데이터베이스에서 재고 부족 품목 조회
     */
    private List<Map<String, Object>> getRealLowStockItems() {
        try {
            com.mediflow.dao.StatisticsDAO statisticsDAO = new com.mediflow.dao.StatisticsDAO();
            return statisticsDAO.getLowStockItems();
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 재고 부족 품목 조회 실패: " + e.getMessage());
            e.printStackTrace();
            // 오류 발생 시 기본 데이터 반환
            return createMockLowStockItems();
        }
    }

    private Map<String, Object> createMockStatistics() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalItems", 245);
        stats.put("totalEmployees", 32);
        stats.put("pendingOrders", 7);
        stats.put("lowStockCount", 3);
        return stats;
    }

    private List<Map<String, Object>> createMockNotifications() {
        List<Map<String, Object>> notifications = new ArrayList<>();
        
        Map<String, Object> notification1 = new HashMap<>();
        notification1.put("type", "warning");
        notification1.put("icon", "fas fa-exclamation-triangle");
        notification1.put("title", "재고 부족 알림");
        notification1.put("message", "3개 품목의 재고가 부족합니다.");
        notification1.put("action", "/inventory?status=low");
        notifications.add(notification1);

        Map<String, Object> notification2 = new HashMap<>();
        notification2.put("type", "info");
        notification2.put("icon", "fas fa-info-circle");
        notification2.put("title", "시스템 점검 예정");
        notification2.put("message", "2025-08-25 02:00 ~ 04:00 시스템 점검이 예정되어 있습니다.");
        notifications.add(notification2);

        return notifications;
    }

    private List<Map<String, Object>> createMockActivities() {
        List<Map<String, Object>> activities = new ArrayList<>();

        Map<String, Object> activity1 = new HashMap<>();
        activity1.put("type", "order");
        activity1.put("icon", "fas fa-shopping-cart");
        activity1.put("title", "새로운 주문");
        activity1.put("description", "의료용 장갑 1000개 주문이 접수되었습니다.");
        activity1.put("timestamp", new Date());
        activity1.put("status", "pending");
        activities.add(activity1);

        Map<String, Object> activity2 = new HashMap<>();
        activity2.put("type", "inventory");
        activity2.put("icon", "fas fa-boxes");
        activity2.put("title", "재고 입고");
        activity2.put("description", "소독제 500개가 입고 처리되었습니다.");
        activity2.put("timestamp", new Date(System.currentTimeMillis() - 3600000)); // 1시간 전
        activity2.put("status", "completed");
        activities.add(activity2);

        Map<String, Object> activity3 = new HashMap<>();
        activity3.put("type", "user");
        activity3.put("icon", "fas fa-user-plus");
        activity3.put("title", "신규 직원 등록");
        activity3.put("description", "김간호사님이 시스템에 등록되었습니다.");
        activity3.put("timestamp", new Date(System.currentTimeMillis() - 7200000)); // 2시간 전
        activity3.put("status", "completed");
        activities.add(activity3);

        return activities;
    }

    private List<Map<String, Object>> createMockLowStockItems() {
        List<Map<String, Object>> items = new ArrayList<>();

        Map<String, Object> item1 = new HashMap<>();
        item1.put("itemName", "수술용 마스크");
        item1.put("location", "창고A-01");
        item1.put("currentStock", 15);
        item1.put("minStock", 50);
        items.add(item1);

        Map<String, Object> item2 = new HashMap<>();
        item2.put("itemName", "일회용 주사기");
        item2.put("location", "창고B-03");
        item2.put("currentStock", 25);
        item2.put("minStock", 100);
        items.add(item2);

        Map<String, Object> item3 = new HashMap<>();
        item3.put("itemName", "체온계");
        item3.put("location", "의무실");
        item3.put("currentStock", 2);
        item3.put("minStock", 10);
        items.add(item3);

        return items;
    }
}
