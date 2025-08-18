//package com.mediflow.controller.dashboard;
//
//import com.mediflow.controller.BaseServlet;
//import com.mediflow.dao.*;
//import com.mediflow.model.*;
//import com.mediflow.util.SessionUtil;
//import jakarta.servlet.ServletException;
//import jakarta.servlet.annotation.WebServlet;
//import jakarta.servlet.http.HttpServletRequest;
//import jakarta.servlet.http.HttpServletResponse;
//
//import java.io.IOException;
//import java.math.BigDecimal;
//import java.time.LocalDateTime;
//import java.util.*;
//
//@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard", "/dashboard/*"})
//public class DashboardServlet extends BaseServlet {
//    
//    private ItemDAO itemDAO;
//    private InventoryDAO inventoryDAO;
//    private OrderDAO orderDAO;
//    private EmployeeDAO employeeDAO;
//    private UserDAO userDAO;
//    
//    @Override
//    public void init() throws ServletException {
//        super.init();
//        this.itemDAO = new ItemDAO();
//        this.inventoryDAO = new InventoryDAO();
//        this.orderDAO = new OrderDAO();
//        this.employeeDAO = new EmployeeDAO();
//        this.userDAO = new UserDAO();
//    }
//    
//    @Override
//    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
//            throws ServletException, IOException {
//        
//        // 세션 검증
//        if (!SessionUtil.isLoggedIn(request)) {
//            response.sendRedirect(request.getContextPath() + "/login");
//            return;
//        }
//        
//        String pathInfo = request.getPathInfo();
//        
//        try {
//            if (pathInfo == null || pathInfo.equals("/")) {
//                showMainDashboard(request, response);
//            } else if (pathInfo.equals("/api/stats")) {
//                getStatisticsAPI(request, response);
//            } else if (pathInfo.equals("/api/chart-data")) {
//                getChartDataAPI(request, response);
//            } else {
//                showMainDashboard(request, response);
//            }
//        } catch (Exception e) {
//            logger.error("Dashboard error: ", e);
//            request.setAttribute("error", "대시보드 로드 중 오류가 발생했습니다.");
//            showMainDashboard(request, response);
//        }
//    }
//    
//    private void showMainDashboard(HttpServletRequest request, HttpServletResponse response) 
//            throws ServletException, IOException {
//        
//        try {
//            // 기본 통계 데이터
//            Map<String, Object> statistics = getDashboardStatistics();
//            request.setAttribute("statistics", statistics);
//            
//            // 최근 활동 데이터
//            List<Map<String, Object>> recentActivities = getRecentActivities();
//            request.setAttribute("recentActivities", recentActivities);
//            
//            // 재고 경고 데이터
//            List<Inventory> lowStockItems = inventoryDAO.getLowStockItems(10);
//            request.setAttribute("lowStockItems", lowStockItems);
//            
//            // 최근 주문 데이터
//            List<Order> recentOrders = orderDAO.getRecentOrders(5);
//            request.setAttribute("recentOrders", recentOrders);
//            
//            // 시스템 알림 데이터
//            List<Map<String, Object>> systemNotifications = getSystemNotifications();
//            request.setAttribute("systemNotifications", systemNotifications);
//            
//            // 차트 데이터
//            Map<String, Object> chartData = getChartData();
//            request.setAttribute("chartData", chartData);
//            
//            request.getRequestDispatcher("/jsp/dashboard/main.jsp").forward(request, response);
//            
//        } catch (Exception e) {
//            logger.error("Dashboard data loading error: ", e);
//            request.setAttribute("error", "대시보드 데이터를 불러오는 중 오류가 발생했습니다.");
//            request.getRequestDispatcher("/jsp/dashboard/main.jsp").forward(request, response);
//        }
//    }
//    
//    private Map<String, Object> getDashboardStatistics() throws Exception {
//        Map<String, Object> stats = new HashMap<>();
//        
//        // 기본 카운트 통계
//        stats.put("totalItems", itemDAO.getTotalCount());
//        stats.put("totalEmployees", employeeDAO.getTotalCount());
//        stats.put("totalOrders", orderDAO.getTotalCount());
//        stats.put("totalUsers", userDAO.getTotalCount());
//        
//        // 상태별 통계
//        stats.put("activeEmployees", employeeDAO.getCountByStatus("ACTIVE"));
//        stats.put("pendingOrders", orderDAO.getCountByStatus("PENDING"));
//        stats.put("lowStockCount", inventoryDAO.getLowStockCount());
//        stats.put("criticalStockCount", inventoryDAO.getCriticalStockCount());
//        
//        // 금액 통계
//        stats.put("totalOrderValue", orderDAO.getTotalOrderValue());
//        stats.put("monthlyOrderValue", orderDAO.getMonthlyOrderValue());
//        
//        // 백분율 통계
//        stats.put("stockEfficiency", calculateStockEfficiency());
//        stats.put("orderFulfillmentRate", calculateOrderFulfillmentRate());
//        
//        return stats;
//    }
//    
//    private List<Map<String, Object>> getRecentActivities() throws Exception {
//        List<Map<String, Object>> activities = new ArrayList<>();
//        
//        // 최근 주문 활동
//        List<Order> recentOrders = orderDAO.getRecentOrders(3);
//        for (Order order : recentOrders) {
//            Map<String, Object> activity = new HashMap<>();
//            activity.put("type", "ORDER");
//            activity.put("icon", "fas fa-shopping-cart");
//            activity.put("title", "새 주문 등록");
//            activity.put("description", "주문 #" + order.getOrderId() + " - " + order.getSupplierName());
//            activity.put("timestamp", order.getCreatedAt());
//            activity.put("status", order.getStatus());
//            activities.add(activity);
//        }
//        
//        // 최근 재고 변동
//        List<Inventory> recentStockChanges = inventoryDAO.getRecentStockChanges(3);
//        for (Inventory inventory : recentStockChanges) {
//            Map<String, Object> activity = new HashMap<>();
//            activity.put("type", "INVENTORY");
//            activity.put("icon", "fas fa-boxes");
//            activity.put("title", "재고 업데이트");
//            activity.put("description", inventory.getItemName() + " - 현재고: " + inventory.getCurrentStock());
//            activity.put("timestamp", inventory.getLastUpdated());
//            activity.put("status", inventory.getStatus());
//            activities.add(activity);
//        }
//        
//        // 시간순 정렬
//        activities.sort((a, b) -> {
//            LocalDateTime timeA = (LocalDateTime) a.get("timestamp");
//            LocalDateTime timeB = (LocalDateTime) b.get("timestamp");
//            return timeB.compareTo(timeA);
//        });
//        
//        return activities.subList(0, Math.min(10, activities.size()));
//    }
//    
//    private List<Map<String, Object>> getSystemNotifications() throws Exception {
//        List<Map<String, Object>> notifications = new ArrayList<>();
//        
//        // 재고 부족 알림
//        int lowStockCount = inventoryDAO.getLowStockCount();
//        if (lowStockCount > 0) {
//            Map<String, Object> notification = new HashMap<>();
//            notification.put("type", "WARNING");
//            notification.put("icon", "fas fa-exclamation-triangle");
//            notification.put("title", "재고 부족 경고");
//            notification.put("message", lowStockCount + "개 품목의 재고가 부족합니다.");
//            notification.put("action", "/inventory?status=low");
//            notification.put("priority", "HIGH");
//            notifications.add(notification);
//        }
//        
//        // 승인 대기 주문
//        int pendingOrders = orderDAO.getCountByStatus("PENDING");
//        if (pendingOrders > 0) {
//            Map<String, Object> notification = new HashMap<>();
//            notification.put("type", "INFO");
//            notification.put("icon", "fas fa-clock");
//            notification.put("title", "승인 대기 주문");
//            notification.put("message", pendingOrders + "개의 주문이 승인을 기다리고 있습니다.");
//            notification.put("action", "/order?status=pending");
//            notification.put("priority", "MEDIUM");
//            notifications.add(notification);
//        }
//        
//        // 시스템 상태 알림
//        Map<String, Object> systemStatus = new HashMap<>();
//        systemStatus.put("type", "SUCCESS");
//        systemStatus.put("icon", "fas fa-check-circle");
//        systemStatus.put("title", "시스템 정상");
//        systemStatus.put("message", "모든 시스템이 정상 작동 중입니다.");
//        systemStatus.put("priority", "LOW");
//        notifications.add(systemStatus);
//        
//        return notifications;
//    }
//    
//    private Map<String, Object> getChartData() throws Exception {
//        Map<String, Object> chartData = new HashMap<>();
//        
//        // 월별 주문 통계 (최근 6개월)
//        Map<String, Integer> monthlyOrders = orderDAO.getMonthlyOrderStats(6);
//        chartData.put("monthlyOrders", monthlyOrders);
//        
//        // 부서별 직원 분포
//        Map<String, Integer> employeeByDepartment = employeeDAO.getEmployeeCountByDepartment();
//        chartData.put("employeeByDepartment", employeeByDepartment);
//        
//        // 재고 상태 분포
//        Map<String, Integer> stockStatus = inventoryDAO.getStockStatusDistribution();
//        chartData.put("stockStatus", stockStatus);
//        
//        // 주문 상태 분포
//        Map<String, Integer> orderStatus = orderDAO.getOrderStatusDistribution();
//        chartData.put("orderStatus", orderStatus);
//        
//        return chartData;
//    }
//    
//    private void getStatisticsAPI(HttpServletRequest request, HttpServletResponse response) 
//            throws IOException {
//        response.setContentType("application/json;charset=UTF-8");
//        
//        try {
//            Map<String, Object> stats = getDashboardStatistics();
//            String jsonResponse = convertToJson(stats);
//            response.getWriter().write(jsonResponse);
//        } catch (Exception e) {
//            logger.error("Statistics API error: ", e);
//            response.getWriter().write("{\"error\":\"통계 데이터 로드 실패\"}");
//        }
//    }
//    
//    private void getChartDataAPI(HttpServletRequest request, HttpServletResponse response) 
//            throws IOException {
//        response.setContentType("application/json;charset=UTF-8");
//        
//        try {
//            Map<String, Object> chartData = getChartData();
//            String jsonResponse = convertToJson(chartData);
//            response.getWriter().write(jsonResponse);
//        } catch (Exception e) {
//            logger.error("Chart data API error: ", e);
//            response.getWriter().write("{\"error\":\"차트 데이터 로드 실패\"}");
//        }
//    }
//    
//    private double calculateStockEfficiency() throws Exception {
//        int totalItems = itemDAO.getTotalCount();
//        int adequateStockItems = inventoryDAO.getAdequateStockCount();
//        
//        if (totalItems == 0) return 0.0;
//        return (double) adequateStockItems / totalItems * 100;
//    }
//    
//    private double calculateOrderFulfillmentRate() throws Exception {
//        int totalOrders = orderDAO.getTotalCount();
//        int completedOrders = orderDAO.getCountByStatus("COMPLETED");
//        
//        if (totalOrders == 0) return 0.0;
//        return (double) completedOrders / totalOrders * 100;
//    }
//    
//    private String convertToJson(Map<String, Object> data) {
//        // 간단한 JSON 변환 (실제로는 Jackson 등 라이브러리 사용 권장)
//        StringBuilder json = new StringBuilder("{");
//        boolean first = true;
//        
//        for (Map.Entry<String, Object> entry : data.entrySet()) {
//            if (!first) json.append(",");
//            json.append("\"").append(entry.getKey()).append("\":");
//            
//            Object value = entry.getValue();
//            if (value instanceof String) {
//                json.append("\"").append(value).append("\"");
//            } else if (value instanceof Map) {
//                json.append(convertMapToJson((Map<String, Object>) value));
//            } else {
//                json.append(value);
//            }
//            first = false;
//        }
//        json.append("}");
//        
//        return json.toString();
//    }
//    
//    private String convertMapToJson(Map<String, Object> map) {
//        StringBuilder json = new StringBuilder("{");
//        boolean first = true;
//        
//        for (Map.Entry<String, Object> entry : map.entrySet()) {
//            if (!first) json.append(",");
//            json.append("\"").append(entry.getKey()).append("\":\"").append(entry.getValue()).append("\"");
//            first = false;
//        }
//        json.append("}");
//        
//        return json.toString();
//    }
//}
