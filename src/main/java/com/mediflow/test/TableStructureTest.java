package com.mediflow.test;

import com.mediflow.util.DBUtil;
import java.sql.*;

/**
 * DB 테이블 구조 확인 테스트
 */
public class TableStructureTest {
    
    public static void main(String[] args) {
        System.out.println("=== DB 테이블 구조 확인 ===");
        
        // suppliers 테이블 구조 확인
        checkTableStructure("suppliers");
        
        // departments 테이블 구조 확인
        checkTableStructure("departments");
        
        // employees 테이블 구조 확인
        checkTableStructure("employees");
        
        // positions 테이블 구조 확인
        checkTableStructure("positions");
        
        // orders 테이블 구조 확인
        checkTableStructure("orders");
        
        // order_items 테이블 구조 확인
        checkTableStructure("order_items");
    }
    
    /**
     * 테이블 구조 확인
     */
    private static void checkTableStructure(String tableName) {
        System.out.println("\n--- " + tableName + " 테이블 구조 ---");
        
        try (Connection conn = DBUtil.getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            
            try (ResultSet rs = metaData.getColumns(null, null, tableName.toUpperCase(), null)) {
                System.out.printf("%-20s %-15s %-10s %-10s %-10s%n", 
                    "컬럼명", "데이터타입", "크기", "NULL", "기본값");
                System.out.println("=".repeat(70));
                
                while (rs.next()) {
                    String columnName = rs.getString("COLUMN_NAME");
                    String dataType = rs.getString("TYPE_NAME");
                    int size = rs.getInt("COLUMN_SIZE");
                    String nullable = rs.getInt("NULLABLE") == 1 ? "NULL" : "NOT NULL";
                    String defaultValue = rs.getString("COLUMN_DEF");
                    
                    System.out.printf("%-20s %-15s %-10s %-10s %-10s%n", 
                        columnName, dataType, size, nullable, defaultValue);
                }
            }
            
            // 테이블 데이터 수 확인
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM " + tableName)) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        System.out.println("데이터 수: " + rs.getInt(1) + "개");
                    }
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ " + tableName + " 테이블 구조 확인 실패: " + e.getMessage());
        }
    }
} 