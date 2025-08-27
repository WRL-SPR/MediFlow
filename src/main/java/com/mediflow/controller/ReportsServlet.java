// /src/main/java/com/mediflow/controller/ReportsServlet.java
package com.mediflow.controller;

import com.mediflow.util.SessionUtil;
import com.mediflow.dao.StatisticsDAO;
import com.mediflow.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;

public class ReportsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final StatisticsDAO statisticsDAO = new StatisticsDAO();
    private final Gson gson = new GsonBuilder().setDateFormat("yyyy-MM-dd HH:mm:ss").create();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 임시로 로그인 체크 비활성화 (테스트용)
        User loggedInUser = SessionUtil.getLoggedInUser(req);
        if (loggedInUser == null) {
            // 로그인하지 않은 사용자도 접근 허용 (테스트용)
            System.out.println("[ReportsServlet] 비로그인 사용자 접근 허용 (테스트용)");
        } else {
            System.out.println("[ReportsServlet] 로그인 사용자 접근: " + loggedInUser.getUsername());
        }

        System.out.println("[ReportsServlet] 리포트 접근 - User: " + loggedInUser.getUsername());
        
        // API 요청인지 확인
        String pathInfo = req.getPathInfo();
        if (pathInfo != null && pathInfo.startsWith("/api/")) {
            handleApiRequest(req, resp, pathInfo);
            return;
        }
        
        // 일반 페이지 요청
        handlePageRequest(req, resp, loggedInUser);
    }

    /**
     * API 요청 처리
     */
    private void handleApiRequest(HttpServletRequest req, HttpServletResponse resp, String pathInfo) 
            throws IOException {
        
        resp.setContentType("application/json; charset=UTF-8");
        
        try {
            String response = "";
            
            switch (pathInfo) {
                case "/api/statistics":
                    response = handleStatisticsApi();
                    break;
                case "/api/department-stats":
                    response = handleDepartmentStatsApi();
                    break;
                case "/api/category-stats":
                    response = handleCategoryStatsApi();
                    break;
                case "/api/low-stock":
                    response = handleLowStockApi();
                    break;
                case "/api/recent-orders":
                    response = handleRecentOrdersApi();
                    break;
                default:
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    response = gson.toJson(Map.of("error", "API 엔드포인트를 찾을 수 없습니다"));
                    break;
            }
            
            resp.getWriter().write(response);
            
        } catch (Exception e) {
            System.err.println("[ReportsServlet] API 처리 중 오류: " + e.getMessage());
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write(gson.toJson(Map.of("error", "서버 내부 오류가 발생했습니다")));
        }
    }

    /**
     * 페이지 요청 처리
     */
    private void handlePageRequest(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws ServletException, IOException {
        
        // 통계 데이터 설정
        Map<String, Object> statistics = statisticsDAO.getSystemStatistics();
        req.setAttribute("statistics", statistics);
        req.setAttribute("user", user);
        
        // JSP로 포워딩
        req.getRequestDispatcher("/jsp/reports/main.jsp").forward(req, resp);
    }

    /**
     * 기본 통계 API
     */
    private String handleStatisticsApi() {
        Map<String, Object> statistics = statisticsDAO.getSystemStatistics();
        return gson.toJson(statistics);
    }

    /**
     * 부서별 통계 API
     */
    private String handleDepartmentStatsApi() {
        List<Map<String, Object>> departmentStats = statisticsDAO.getEmployeeCountByDepartment();
        return gson.toJson(departmentStats);
    }

    /**
     * 카테고리별 통계 API
     */
    private String handleCategoryStatsApi() {
        List<Map<String, Object>> categoryStats = statisticsDAO.getItemCountByCategory();
        return gson.toJson(categoryStats);
    }

    /**
     * 재고 부족 품목 API
     */
    private String handleLowStockApi() {
        List<Map<String, Object>> lowStockItems = statisticsDAO.getLowStockItems();
        return gson.toJson(lowStockItems);
    }

    /**
     * 최근 주문 API
     */
    private String handleRecentOrdersApi() {
        List<Map<String, Object>> recentOrders = statisticsDAO.getRecentOrders();
        return gson.toJson(recentOrders);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "POST 메소드는 지원하지 않습니다");
    }
}
