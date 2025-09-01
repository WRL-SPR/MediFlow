package com.mediflow.dao;

import com.mediflow.util.DBUtil;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

/**
 * 대시보드 통계 데이터를 조회하는 DAO
 */
public class StatisticsDAO {
    
    /**
     * 대시보드 통계 데이터 조회
     */
    public Map<String, Object> getDashboardStatistics() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DBUtil.getConnection()) {
            // 총 품목 수
            stats.put("totalItems", getTotalItemsCount(conn));
            
            // 총 직원 수
            stats.put("totalEmployees", getTotalEmployeesCount(conn));
            
            // 승인 대기 주문 수
            stats.put("pendingOrders", getPendingOrdersCount(conn));
            
            // 재고 부족 품목 수
            stats.put("lowStockCount", getLowStockCount(conn));
            
        } catch (SQLException e) {
            System.err.println("[StatisticsDAO] 통계 데이터 조회 중 오류: " + e.getMessage());
            // 오류 발생 시 기본값 설정
            stats.put("totalItems", 0);
            stats.put("totalEmployees", 0);
            stats.put("pendingOrders", 0);
            stats.put("lowStockCount", 0);
            throw e;
        }
        
        return stats;
    }
    
    /**
     * 총 품목 수 조회
     */
    private int getTotalItemsCount(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM items";
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
    
    /**
     * 총 직원 수 조회
     */
    private int getTotalEmployeesCount(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE status = 'ACTIVE'";
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
    
    /**
     * 승인 대기 주문 수 조회
     */
    private int getPendingOrdersCount(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders WHERE status = 'PENDING'";
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
    
    /**
     * 재고 부족 품목 수 조회
     */
    private int getLowStockCount(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM inventory i " +
                    "JOIN items it ON i.item_id = it.item_id " +
                    "WHERE i.current_stock <= 10";
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
    
    /**
     * 재고 부족 품목 상세 정보 조회
     */
    public java.util.List<Map<String, Object>> getLowStockItems() throws SQLException {
        java.util.List<Map<String, Object>> items = new java.util.ArrayList<>();
        
        String sql = "SELECT it.item_name, i.location_code, i.current_stock, it.min_stock_level " +
                    "FROM inventory i " +
                    "JOIN items it ON i.item_id = it.item_id " +
                    "WHERE i.current_stock <= 10 " +
                    "ORDER BY i.current_stock ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("itemName", rs.getString("item_name"));
                item.put("location", rs.getString("location_code"));
                item.put("currentStock", rs.getInt("current_stock"));
                item.put("minStock", rs.getInt("min_stock_level"));
                items.add(item);
            }
        }
        
        return items;
    }
    
    /**
     * 최근 활동 내역 조회
     */
    public java.util.List<Map<String, Object>> getRecentActivities() throws SQLException {
        java.util.List<Map<String, Object>> activities = new java.util.ArrayList<>();
        
        // 최근 주문 활동
        String orderSql = "SELECT 'order' as type, 'fas fa-shopping-cart' as icon, " +
                         "'새로운 주문' as title, " +
                         "CONCAT(item_name, ' ', quantity, '개 주문') as description, " +
                         "created_date as timestamp, status " +
                         "FROM orders o " +
                         "JOIN order_items oi ON o.order_id = oi.order_id " +
                         "JOIN items i ON oi.item_id = i.item_id " +
                         "WHERE o.created_date >= SYSDATE - 1 " +
                         "ORDER BY o.created_date DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(orderSql);
             ResultSet rs = pstmt.executeQuery()) {
            
            int count = 0;
            while (rs.next() && count < 3) {
                Map<String, Object> activity = new HashMap<>();
                activity.put("type", rs.getString("type"));
                activity.put("icon", rs.getString("icon"));
                activity.put("title", rs.getString("title"));
                activity.put("description", rs.getString("description"));
                activity.put("timestamp", rs.getTimestamp("timestamp"));
                activity.put("status", rs.getString("status"));
                activities.add(activity);
                count++;
            }
        }
        
        return activities;
    }
} 