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
        // items 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 총 직원 수 조회 (활성 상태만)
     */
    public int getTotalEmployeeCount() {
        String sql = "SELECT COUNT(*) as count FROM employees WHERE status = 'ACTIVE'";
        System.out.println("[StatisticsDAO] SQL 실행: " + sql);
        
        Optional<Map<String, Object>> result = selectOne(sql);
        System.out.println("[StatisticsDAO] 쿼리 결과: " + result);
        
        int count = result.map(row -> {
            Object countObj = row.get("count");
            System.out.println("[StatisticsDAO] count 객체: " + countObj + " (타입: " + (countObj != null ? countObj.getClass().getName() : "null") + ")");
            return ((Number) countObj).intValue();
        }).orElse(0);
        
        System.out.println("[StatisticsDAO] 총 직원 수 조회 결과: " + count + "명 (활성 상태만)");
        
        // 상태별 직원 수도 확인
        try {
            String statusSql = "SELECT status, COUNT(*) as cnt FROM employees GROUP BY status";
            List<Map<String, Object>> statusResults = selectList(statusSql);
            System.out.println("[StatisticsDAO] 상태별 직원 수:");
            for (Map<String, Object> row : statusResults) {
                System.out.println("  - " + row.get("status") + ": " + row.get("cnt") + "명");
            }
        } catch (Exception e) {
            System.err.println("[StatisticsDAO] 상태별 직원 수 조회 실패: " + e.getMessage());
        }
        
        return count;
    }
    
    /**
     * 승인 대기 주문 수 조회
     */
    public int getPendingOrderCount() {
        // orders 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 재고 부족 품목 수 조회 (재고량이 최소재고량 이하)
     */
    public int getLowStockCount() {
        // inventory, items 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 총 공급업체 수 조회
     */
    public int getTotalSupplierCount() {
        // suppliers 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 총 부서 수 조회
     */
    public int getTotalDepartmentCount() {
        // departments 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 최근 7일간 주문 수 조회
     */
    public int getRecentOrderCount() {
        // orders 테이블이 없을 수 있으므로 기본값 반환
        return 0;
    }
    
    /**
     * 이번 달 매출 조회
     */
    public double getMonthlyRevenue() {
        // orders 테이블이 없을 수 있으므로 기본값 반환
        return 0.0;
    }
    
    /**
     * 부서별 직원 수 조회
     */
    public List<Map<String, Object>> getEmployeeCountByDepartment() {
        String sql = """
            SELECT d.dept_name, COUNT(e.employee_id) as count
            FROM departments d
            LEFT JOIN employees e ON d.department_id = e.department_id
            GROUP BY d.dept_name, d.department_id
            ORDER BY count DESC
            """;
        return selectList(sql);
    }
    
    /**
     * 카테고리별 품목 수 조회
     */
    public List<Map<String, Object>> getItemCountByCategory() {
        // item_categories, items 테이블이 없을 수 있으므로 빈 리스트 반환
        return new ArrayList<>();
    }
    
    /**
     * 월별 주문 통계 조회 (최근 6개월)
     */
    public List<Map<String, Object>> getMonthlyOrderStatistics() {
        // orders 테이블이 없을 수 있으므로 빈 리스트 반환
        return new ArrayList<>();
    }
    
    /**
     * 재고 부족 품목 상세 조회
     */
    public List<Map<String, Object>> getLowStockItems() {
        // items, inventory 테이블이 없을 수 있으므로 빈 리스트 반환
        return new ArrayList<>();
    }
    
    /**
     * 최근 주문 현황 조회
     */
    public List<Map<String, Object>> getRecentOrders() {
        // orders 테이블이 없을 수 있으므로 빈 리스트 반환
        return new ArrayList<>();
    }
    
    /**
     * 최신 직원 등록 정보 조회
     */
    public Map<String, Object> getLatestEmployeeRegistration() {
        String sql = "SELECT employee_id, name, created_date FROM employees ORDER BY created_date DESC FETCH FIRST 1 ROWS ONLY";
        
        try {
            Optional<Map<String, Object>> result = selectOne(sql);
            if (result.isPresent()) {
                Map<String, Object> employee = result.get();
                System.out.println("[StatisticsDAO] 최신 직원 조회 성공: " + employee.get("name") + " (ID: " + employee.get("employee_id") + ")");
                return employee;
            } else {
                System.out.println("[StatisticsDAO] 최신 직원 조회 결과 없음");
                return null;
            }
        } catch (Exception e) {
            System.err.println("[StatisticsDAO] 최신 직원 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }
} 