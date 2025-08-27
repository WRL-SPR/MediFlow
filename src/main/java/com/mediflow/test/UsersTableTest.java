package com.mediflow.test;

import com.mediflow.util.DBUtil;
import java.sql.*;

/**
 * users 테이블 구조 확인 테스트
 */
public class UsersTableTest {
    
    public static void main(String[] args) {
        System.out.println("=== users 테이블 구조 확인 ===");
        
        try (Connection conn = DBUtil.getConnection()) {
            // users 테이블 존재 여부 확인
            DatabaseMetaData metaData = conn.getMetaData();
            
            // users 테이블의 컬럼 정보 조회
            System.out.println("\n--- users 테이블 컬럼 정보 ---");
            try (ResultSet columns = metaData.getColumns(null, "PROJECT2_2504_TEAM1", "USERS", null)) {
                while (columns.next()) {
                    String columnName = columns.getString("COLUMN_NAME");
                    String dataType = columns.getString("TYPE_NAME");
                    int size = columns.getInt("COLUMN_SIZE");
                    String nullable = columns.getString("IS_NULLABLE");
                    String defaultValue = columns.getString("COLUMN_DEF");
                    
                    System.out.printf("컬럼명: %-20s | 타입: %-15s | 크기: %-5s | NULL: %-3s | 기본값: %s%n",
                        columnName, dataType, size, nullable, defaultValue != null ? defaultValue : "null");
                }
            }
            
            // users 테이블의 데이터 개수 확인
            System.out.println("\n--- users 테이블 데이터 확인 ---");
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users")) {
                if (rs.next()) {
                    System.out.println("users 테이블 데이터 수: " + rs.getInt(1) + "개");
                }
            }
            
            // users 테이블의 샘플 데이터 확인
            System.out.println("\n--- users 테이블 샘플 데이터 ---");
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery("SELECT * FROM users WHERE ROWNUM <= 3")) {
                
                ResultSetMetaData rsMetaData = rs.getMetaData();
                int columnCount = rsMetaData.getColumnCount();
                
                // 컬럼명 출력
                System.out.print("| ");
                for (int i = 1; i <= columnCount; i++) {
                    System.out.print(rsMetaData.getColumnName(i) + " | ");
                }
                System.out.println();
                
                // 구분선 출력
                System.out.print("| ");
                for (int i = 1; i <= columnCount; i++) {
                    System.out.print("--- | ");
                }
                System.out.println();
                
                // 데이터 출력
                while (rs.next()) {
                    System.out.print("| ");
                    for (int i = 1; i <= columnCount; i++) {
                        Object value = rs.getObject(i);
                        System.out.print((value != null ? value.toString() : "null") + " | ");
                    }
                    System.out.println();
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ 데이터베이스 오류: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("❌ 시스템 오류: " + e.getMessage());
            e.printStackTrace();
        }
    }
} 