package com.mediflow.controller.dashboard;

import com.mediflow.dao.DataAuditLogDAO;
import com.mediflow.dao.StatisticsDAO;
import com.mediflow.model.DataAuditLog;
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
    private DataAuditLogDAO dataAuditLogDAO;
    private StatisticsDAO statisticsDAO;
    
    @Override
    public void init() throws ServletException {
        dataAuditLogDAO = new DataAuditLogDAO();
        statisticsDAO = new StatisticsDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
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

        // 통계 데이터 설정 (임시 데이터)
        Map<String, Object> statistics = createMockStatistics();
        req.setAttribute("statistics", statistics);

        // 시스템 알림 설정
        List<Map<String, Object>> notifications = createMockNotifications();
        req.setAttribute("systemNotifications", notifications);

        // 최근 활동 설정
        List<Map<String, Object>> activities = getRecentActivities();
        req.setAttribute("recentActivities", activities);

        // 재고 부족 품목 (경고가 있는 경우)
        if ((Integer) statistics.get("lowStockCount") > 0) {
            List<Map<String, Object>> lowStockItems = createMockLowStockItems();
            req.setAttribute("lowStockItems", lowStockItems);
        }

        // 캐시 무효화 헤더 설정
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setHeader("Expires", "0");
        
        System.out.println("[DashboardServlet] 대시보드 페이지 포워딩 - totalEmployees: " + statistics.get("totalEmployees"));
        req.getRequestDispatcher("/jsp/dashboard/main.jsp").forward(req, resp);
    }

    private Map<String, Object> createMockStatistics() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalItems", 245);
        
        // 실제 데이터베이스에서 직원 수 조회
        try {
            int totalEmployees = statisticsDAO.getTotalEmployeeCount();
            stats.put("totalEmployees", totalEmployees);
            System.out.println("[DashboardServlet] 실제 직원 수: " + totalEmployees);
            System.out.println("[DashboardServlet] 통계 맵에 설정된 totalEmployees: " + stats.get("totalEmployees"));
            

            
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 직원 수 조회 실패: " + e.getMessage());
            e.printStackTrace();
            stats.put("totalEmployees", 0); // 오류 시 0으로 설정
        }
        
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

    private List<Map<String, Object>> getRecentActivities() {
        List<Map<String, Object>> activities = new ArrayList<>();
        
        System.out.println("[DashboardServlet] 최근 활동 조회 시작");
        
        try {
            // 최신 직원 등록 활동을 StatisticsDAO를 통해 조회
            Map<String, Object> latestEmployee = statisticsDAO.getLatestEmployeeRegistration();
            if (latestEmployee != null) {
                System.out.println("[DashboardServlet] 최신 직원 등록 발견: " + latestEmployee.get("name") + " (등록일: " + latestEmployee.get("created_date") + ")");
                
                Map<String, Object> activity = new HashMap<>();
                activity.put("type", "user");
                activity.put("icon", "fas fa-user-plus");
                activity.put("title", "신규 직원 등록");
                activity.put("description", latestEmployee.get("name") + "님이 시스템에 등록되었습니다.");
                activity.put("timestamp", latestEmployee.get("created_date"));
                activity.put("status", "completed");
                activities.add(activity);
                
                System.out.println("[DashboardServlet] 직원 등록 활동 추가 완료: " + latestEmployee.get("name") + "님");
            } else {
                System.out.println("[DashboardServlet] 최신 직원 등록 정보를 찾을 수 없습니다.");
            }
            
            // 기본 활동들을 추가 (총 3개가 되도록 조절)
            System.out.println("[DashboardServlet] 기본 활동들을 추가합니다.");
            List<Map<String, Object>> defaultActivities = createDefaultActivities();
            
            // 데이터베이스 활동 수에 따라 기본 활동 조절
            int remainingSlots = 3 - activities.size();
            if (remainingSlots > 0) {
                activities.addAll(defaultActivities.subList(0, Math.min(remainingSlots, defaultActivities.size())));
            }
            
            // 전체 활동을 시간순으로 정렬 (최신순)
            activities.sort((a, b) -> {
                Date dateA = (Date) a.get("timestamp");
                Date dateB = (Date) b.get("timestamp");
                return dateB.compareTo(dateA);
            });
            
            // 정확히 3개만 유지
            if (activities.size() > 3) {
                activities = activities.subList(0, 3);
            }
            
            System.out.println("[DashboardServlet] 최종 활동 수: " + activities.size() + "개");
            
        } catch (Exception e) {
            System.err.println("[DashboardServlet] 활동 로그 조회 실패: " + e.getMessage());
            e.printStackTrace();
            // 오류 발생 시 기본 활동 3개만 반환
            activities.addAll(createDefaultActivities());
            if (activities.size() > 3) {
                activities = activities.subList(0, 3);
            }
        }
        
        return activities;
    }
    
    private String extractNameFromNewValues(String newValues) {
        try {
            if (newValues.contains("name=")) {
                String[] parts = newValues.split(",");
                for (String part : parts) {
                    if (part.trim().startsWith("name=")) {
                        return part.trim().substring(5); // "name=" 제거
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("이름 추출 실패: " + e.getMessage());
        }
        return null;
    }
    

    

    
    private List<Map<String, Object>> createDefaultActivities() {
        List<Map<String, Object>> activities = new ArrayList<>();

        Map<String, Object> activity1 = new HashMap<>();
        activity1.put("type", "order");
        activity1.put("icon", "fas fa-shopping-cart");
        activity1.put("title", "새로운 주문");
        activity1.put("description", "의료용 장갑 1000개 주문이 접수되었습니다.");
        activity1.put("timestamp", new Date(System.currentTimeMillis() - 86400000)); // 1일 전
        activity1.put("status", "pending");
        activities.add(activity1);

        Map<String, Object> activity2 = new HashMap<>();
        activity2.put("type", "inventory");
        activity2.put("icon", "fas fa-boxes");
        activity2.put("title", "재고 입고");
        activity2.put("description", "소독제 500개가 입고 처리되었습니다.");
        activity2.put("timestamp", new Date(System.currentTimeMillis() - 172800000)); // 2일 전
        activity2.put("status", "completed");
        activities.add(activity2);

        Map<String, Object> activity3 = new HashMap<>();
        activity3.put("type", "system");
        activity3.put("icon", "fas fa-cog");
        activity3.put("title", "시스템 점검");
        activity3.put("description", "정기 시스템 점검이 완료되었습니다.");
        activity3.put("timestamp", new Date(System.currentTimeMillis() - 259200000)); // 3일 전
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
