package com.mediflow.test;

import com.mediflow.util.DBUtil;
import com.mediflow.dao.SupplierDAO;
import com.mediflow.dao.DepartmentDAO;
import com.mediflow.dao.EmployeeDAO;
import com.mediflow.dao.PositionDAO;

import java.sql.Connection;
import java.sql.SQLException;

/**
 * DB 연결 및 DAO 테스트 클래스
 */
public class DBConnectionTest {
    
    public static void main(String[] args) {
        System.out.println("=== MediFlow DB 연결 테스트 시작 ===");
        
        // 1. DBUtil 연결 테스트
        testDBUtilConnection();
        
        // 2. SupplierDAO 테스트
        testSupplierDAO();
        
        // 3. DepartmentDAO 테스트
        testDepartmentDAO();
        
        // 4. EmployeeDAO 테스트
        testEmployeeDAO();
        
        // 5. PositionDAO 테스트
        testPositionDAO();
        
        System.out.println("=== 모든 테스트 완료 ===");
    }
    
    /**
     * DBUtil 연결 테스트
     */
    private static void testDBUtilConnection() {
        System.out.println("\n--- DBUtil 연결 테스트 ---");
        
        try {
            // 연결 테스트
            boolean isConnected = DBUtil.testConnection();
            if (isConnected) {
                System.out.println("✅ DBUtil 연결 성공");
                
                // 연결 정보 출력
                DBUtil.printConnectionInfo();
            } else {
                System.out.println("❌ DBUtil 연결 실패");
            }
            
            // 직접 연결 테스트
            try (Connection conn = DBUtil.getConnection()) {
                if (conn != null && !conn.isClosed()) {
                    System.out.println("✅ 직접 연결 성공");
                    System.out.println("데이터베이스: " + conn.getMetaData().getDatabaseProductName());
                    System.out.println("버전: " + conn.getMetaData().getDatabaseProductVersion());
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ DBUtil 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * SupplierDAO 테스트
     */
    private static void testSupplierDAO() {
        System.out.println("\n--- SupplierDAO 테스트 ---");
        
        try {
            SupplierDAO supplierDAO = new SupplierDAO();
            
            // 공급업체 수 조회
            int count = supplierDAO.getSupplierCount();
            System.out.println("✅ 공급업체 수 조회 성공: " + count + "개");
            
            // 모든 활성 공급업체 조회
            var suppliers = supplierDAO.getAllActiveSuppliers();
            System.out.println("✅ 활성 공급업체 조회 성공: " + suppliers.size() + "개");
            
        } catch (SQLException e) {
            System.err.println("❌ SupplierDAO 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * DepartmentDAO 테스트
     */
    private static void testDepartmentDAO() {
        System.out.println("\n--- DepartmentDAO 테스트 ---");
        
        try {
            DepartmentDAO departmentDAO = new DepartmentDAO();
            
            // 부서 수 조회
            int count = departmentDAO.getDepartmentCount();
            System.out.println("✅ 부서 수 조회 성공: " + count + "개");
            
            // 모든 부서 조회
            var departments = departmentDAO.getAllDepartments();
            System.out.println("✅ 모든 부서 조회 성공: " + departments.size() + "개");
            
            // 부서별 통계 조회
            var departmentsWithStats = departmentDAO.getDepartmentsWithStats();
            System.out.println("✅ 부서별 통계 조회 성공: " + departmentsWithStats.size() + "개");
            
        } catch (SQLException e) {
            System.err.println("❌ DepartmentDAO 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * EmployeeDAO 테스트
     */
    private static void testEmployeeDAO() {
        System.out.println("\n--- EmployeeDAO 테스트 ---");
        
        try {
            EmployeeDAO employeeDAO = new EmployeeDAO();
            
            // 직원 수 조회
            int count = employeeDAO.getEmployeeCount();
            System.out.println("✅ 직원 수 조회 성공: " + count + "개");
            
            // 모든 활성 직원 조회
            var employees = employeeDAO.getAllActiveEmployees();
            System.out.println("✅ 활성 직원 조회 성공: " + employees.size() + "개");
            
        } catch (SQLException e) {
            System.err.println("❌ EmployeeDAO 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * PositionDAO 테스트
     */
    private static void testPositionDAO() {
        System.out.println("\n--- PositionDAO 테스트 ---");
        
        try {
            PositionDAO positionDAO = new PositionDAO();
            
            // 직급 수 조회
            int count = positionDAO.getPositionCount();
            System.out.println("✅ 직급 수 조회 성공: " + count + "개");
            
            // 모든 직급 조회
            var positions = positionDAO.getAllPositions();
            System.out.println("✅ 모든 직급 조회 성공: " + positions.size() + "개");
            
            // 직급별 직원 수 조회
            var positionsWithEmployeeCount = positionDAO.getPositionsWithEmployeeCount();
            System.out.println("✅ 직급별 직원 수 조회 성공: " + positionsWithEmployeeCount.size() + "개");
            
        } catch (SQLException e) {
            System.err.println("❌ PositionDAO 테스트 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }
} 