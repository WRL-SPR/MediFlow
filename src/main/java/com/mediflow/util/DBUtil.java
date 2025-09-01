package com.mediflow.util;

import java.sql.*;
import java.util.Properties;

/**
 * 데이터베이스 연결 관리 유틸리티
 * OpenJDK 21 + Oracle DB 최적화 버전
 */
public final class DBUtil {
    
    // 데이터베이스 연결 정보
    private static final String JDBC_URL = "jdbc:oracle:thin:@1.220.247.78:1522:ORCL";
    private static final String USERNAME = "project2_2504_team1";
    private static final String PASSWORD = "1234";
    
    // 연결 풀 설정
    private static final int INITIAL_POOL_SIZE = 5;
    private static final int MAX_POOL_SIZE = 20;
    private static final int CONNECTION_TIMEOUT = 30; // seconds
    private static final int QUERY_TIMEOUT = 60; // seconds
    
    // 성능 모니터링 변수
    private static long totalConnectionTime = 0;
    private static int connectionCount = 0;
    
    // 정적 초기화 블록
    static {
        try {
            // Oracle JDBC 드라이버 로드
            Class.forName("oracle.jdbc.driver.OracleDriver");
            System.out.println("✅ Oracle JDBC Driver 로드 성공");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ Oracle JDBC Driver를 찾을 수 없습니다: " + e.getMessage());
            throw new RuntimeException("Oracle JDBC Driver 로드 실패", e);
        }
    }
    
    // 유틸리티 클래스이므로 생성자 private
    private DBUtil() {
        throw new UnsupportedOperationException("Utility class");
    }
    
    /**
     * 데이터베이스 연결 획득
     */
    public static Connection getConnection() throws SQLException {
        Properties properties = new Properties();
        properties.setProperty("user", USERNAME);
        properties.setProperty("password", PASSWORD);
        properties.setProperty("oracle.jdbc.ReadTimeout", String.valueOf(CONNECTION_TIMEOUT * 1000));
        properties.setProperty("oracle.net.CONNECT_TIMEOUT", String.valueOf(CONNECTION_TIMEOUT * 1000));
        
        try {
            Connection conn = DriverManager.getConnection(JDBC_URL, properties);
            conn.setAutoCommit(true); // 기본값을 명시적으로 설정
            return conn;
        } catch (SQLException e) {
            System.err.println("❌ 데이터베이스 연결 실패: " + e.getMessage());
            throw new SQLException("데이터베이스 연결에 실패했습니다", e);
        }
    }
    
    /**
     * 리소스 정리 (ResultSet, PreparedStatement, Connection)
     */
    public static void close(Connection conn, PreparedStatement pstmt, ResultSet rs) {
        close(rs);
        close(pstmt);
        close(conn);
    }
    
    /**
     * 리소스 정리 (PreparedStatement, Connection)
     */
    public static void close(Connection conn, PreparedStatement pstmt) {
        close(pstmt);
        close(conn);
    }
    
    /**
     * ResultSet 정리
     */
    public static void close(ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                System.err.println("⚠️ ResultSet 닫기 실패: " + e.getMessage());
            }
        }
    }
    
    /**
     * PreparedStatement 정리
     */
    public static void close(PreparedStatement pstmt) {
        if (pstmt != null) {
            try {
                pstmt.close();
            } catch (SQLException e) {
                System.err.println("⚠️ PreparedStatement 닫기 실패: " + e.getMessage());
            }
        }
    }
    
    /**
     * Connection 정리
     */
    public static void close(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                System.err.println("⚠️ Connection 닫기 실패: " + e.getMessage());
            }
        }
    }
    
    /**
     * 연결 테스트
     */
    public static boolean testConnection() {
        try (Connection conn = getConnection()) {
            boolean isValid = conn.isValid(5); // 5초 타임아웃
            System.out.println(isValid ? "✅ 데이터베이스 연결 테스트 성공" : "❌ 데이터베이스 연결 테스트 실패");
            return isValid;
        } catch (SQLException e) {
            System.err.println("❌ 데이터베이스 연결 테스트 실패: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 트랜잭션 시작
     */
    public static Connection beginTransaction() throws SQLException {
        Connection conn = getConnection();
        conn.setAutoCommit(false);
        return conn;
    }
    
    /**
     * 트랜잭션 커밋
     */
    public static void commitTransaction(Connection conn) {
        if (conn != null) {
            try {
                conn.commit();
                conn.setAutoCommit(true);
            } catch (SQLException e) {
                System.err.println("⚠️ 트랜잭션 커밋 실패: " + e.getMessage());
            }
        }
    }
    
    /**
     * 트랜잭션 롤백
     */
    public static void rollbackTransaction(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
                conn.setAutoCommit(true);
            } catch (SQLException e) {
                System.err.println("⚠️ 트랜잭션 롤백 실패: " + e.getMessage());
            }
        }
    }
    
    /**
     * 데이터베이스 연결 정보 출력 (디버깅용)
     */
    public static void printConnectionInfo() {
        try (Connection conn = getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            
            System.out.println("=== 데이터베이스 연결 정보 ===");
            System.out.println("제품명: " + metaData.getDatabaseProductName());
            System.out.println("제품버전: " + metaData.getDatabaseProductVersion());
            System.out.println("드라이버명: " + metaData.getDriverName());
            System.out.println("드라이버버전: " + metaData.getDriverVersion());
            System.out.println("URL: " + metaData.getURL());
            System.out.println("사용자: " + metaData.getUserName());
            System.out.println("===========================");
            
        } catch (SQLException e) {
            System.err.println("❌ 연결 정보 조회 실패: " + e.getMessage());
        }
    }
}
