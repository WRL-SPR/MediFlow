package com.mediflow.dao;

import java.util.*;
import java.sql.*;

/**
 * 통계 데이터 액세스 객체
 * MediFlow 시스템의 다양한 통계 정보를 조회합니다.
 */
public class StatisticsDAO extends BaseDAO {
    
    /**
     * 전체 통계 데이터 조회
     */
    public Map<String, Object> getSystemStatistics() {
        Map<String, Object> stats = new HashMap<>();
        
        try {
            stats.put("totalItems", getTotalItemCount());
            stats.put("totalEmployees", getTotalEmployeeCount());
            stats.put("pendingOrders", getPendingOrderCount());
            stats.put("lowStockCount", getLowStockCount());
            stats.put("totalSuppliers", getTotalSupplierCount());
            stats.put("totalDepartments", getTotalDepartmentCount());
            stats.put("recentOrders", getRecentOrderCount());
            stats.put("monthlyRevenue", getMonthlyRevenue());
            
        } catch (Exception e) {
            System.err.println("[StatisticsDAO] 통계 데이터 조회 실패: " + e.getMessage());
            // 기본값 설정
            stats.put("totalItems", 0);
            stats.put("totalEmployees", 0);
            stats.put("pendingOrders", 0);
            stats.put("lowStockCount", 0);
            stats.put("totalSuppliers", 0);
            stats.put("totalDepartments", 0);
            stats.put("recentOrders", 0);
            stats.put("monthlyRevenue", 0);
        }
        
        return stats;
    }
    
    /**
     * 총 품목 수 조회
     */
    public int getTotalItemCount() {
        String sql = "SELECT COUNT(*) FROM items WHERE is_active = 'Y'";
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 총 직원 수 조회
     */
    public int getTotalEmployeeCount() {
        String sql = "SELECT COUNT(*) FROM employees WHERE is_active = 'Y'";
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 승인 대기 주문 수 조회
     */
    public int getPendingOrderCount() {
        String sql = "SELECT COUNT(*) FROM orders WHERE status = 'PENDING'";
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 재고 부족 품목 수 조회 (재고량이 최소재고량 이하)
     */
    public int getLowStockCount() {
        String sql = """
            SELECT COUNT(*) FROM inventory i 
            JOIN items it ON i.item_id = it.item_id 
            WHERE i.quantity <= it.min_quantity AND it.is_active = 'Y'
            """;
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 총 공급업체 수 조회
     */
    public int getTotalSupplierCount() {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE is_active = 'Y'";
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 총 부서 수 조회
     */
    public int getTotalDepartmentCount() {
        String sql = "SELECT COUNT(*) FROM departments WHERE is_active = 'Y'";
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 최근 7일간 주문 수 조회
     */
    public int getRecentOrderCount() {
        String sql = """
            SELECT COUNT(*) FROM orders 
            WHERE order_date >= SYSDATE - 7
            """;
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("count")).intValue()).orElse(0);
    }
    
    /**
     * 이번 달 매출 조회
     */
    public double getMonthlyRevenue() {
        String sql = """
            SELECT NVL(SUM(total_amount), 0) as revenue 
            FROM orders 
            WHERE EXTRACT(YEAR FROM order_date) = EXTRACT(YEAR FROM SYSDATE)
            AND EXTRACT(MONTH FROM order_date) = EXTRACT(MONTH FROM SYSDATE)
            AND status = 'COMPLETED'
            """;
        Optional<Map<String, Object>> result = selectOne(sql);
        return result.map(row -> ((Number) row.get("revenue")).doubleValue()).orElse(0.0);
    }
    
    /**
     * 부서별 직원 수 조회
     */
    public List<Map<String, Object>> getEmployeeCountByDepartment() {
        String sql = """
            SELECT d.dept_name, COUNT(e.employee_id) as count
            FROM departments d
            LEFT JOIN employees e ON d.department_id = e.department_id AND e.is_active = 'Y'
            WHERE d.is_active = 'Y'
            GROUP BY d.dept_name, d.department_id
            ORDER BY count DESC
            """;
        return selectList(sql);
    }
    
    /**
     * 카테고리별 품목 수 조회
     */
    public List<Map<String, Object>> getItemCountByCategory() {
        String sql = """
            SELECT ic.category_name, COUNT(i.item_id) as count
            FROM item_categories ic
            LEFT JOIN items i ON ic.category_id = i.category_id AND i.is_active = 'Y'
            WHERE ic.is_active = 'Y'
            GROUP BY ic.category_name, ic.category_id
            ORDER BY count DESC
            """;
        return selectList(sql);
    }
    
    /**
     * 월별 주문 통계 조회 (최근 6개월)
     */
    public List<Map<String, Object>> getMonthlyOrderStatistics() {
        String sql = """
            SELECT 
                TO_CHAR(order_date, 'YYYY-MM') as month,
                COUNT(*) as order_count,
                NVL(SUM(total_amount), 0) as total_revenue
            FROM orders
            WHERE order_date >= ADD_MONTHS(SYSDATE, -6)
            GROUP BY TO_CHAR(order_date, 'YYYY-MM')
            ORDER BY month DESC
            """;
        return selectList(sql);
    }
    
    /**
     * 재고 부족 품목 상세 조회
     */
    public List<Map<String, Object>> getLowStockItems() {
        String sql = """
            SELECT 
                i.item_name,
                i.item_code,
                ic.category_name,
                i.min_quantity,
                NVL(inv.quantity, 0) as current_quantity,
                (i.min_quantity - NVL(inv.quantity, 0)) as shortage
            FROM items i
            JOIN item_categories ic ON i.category_id = ic.category_id
            LEFT JOIN inventory inv ON i.item_id = inv.item_id
            WHERE i.is_active = 'Y' 
            AND NVL(inv.quantity, 0) <= i.min_quantity
            ORDER BY shortage DESC
            """;
        return selectList(sql);
    }
    
    /**
     * 최근 주문 현황 조회
     */
    public List<Map<String, Object>> getRecentOrders() {
        String sql = """
            SELECT 
                o.order_id,
                o.order_date,
                o.total_amount,
                o.status,
                s.supplier_name
            FROM orders o
            LEFT JOIN suppliers s ON o.supplier_id = s.supplier_id
            ORDER BY o.order_date DESC
            FETCH FIRST 10 ROWS ONLY
            """;
        return selectList(sql);
    }
} 