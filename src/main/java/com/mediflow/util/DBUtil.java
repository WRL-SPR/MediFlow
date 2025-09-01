package com.mediflow.util;

import java.sql.*;
import java.util.Properties;

/**
 * 데이터베이스 연결 관리 유틸리티
 * OpenJDK 21 + Oracle DB 최적화 버전
 * 직접 연결 방식 사용 (JNDI 의존성 제거)
 */
public final class DBUtil {
    
    // 데이터베이스 연결 정보
    private static final String JDBC_URL = "jdbc:oracle:thin:@1.220.247.78:1522:ORCL";
    private static final String USERNAME = "project2_2504_team1";
    private static final String PASSWORD = "1234";
    
    // 연결 풀 설정 (수동 관리)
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
     * 데이터베이스 연결 획득 (직접 연결)
     */
    public static Connection getConnection() throws SQLException {
        return getConnectionDirect();
    }
    
    /**
     * 직접 데이터베이스 연결
     */
    private static Connection getConnectionDirect() throws SQLException {
        Properties properties = new Properties();
        properties.setProperty("user", USERNAME);
        properties.setProperty("password", PASSWORD);
        properties.setProperty("oracle.jdbc.ReadTimeout", String.valueOf(CONNECTION_TIMEOUT * 1000));
        properties.setProperty("oracle.net.CONNECT_TIMEOUT", String.valueOf(CONNECTION_TIMEOUT * 1000));
        
        long startTime = System.currentTimeMillis();
        
        try {
            Connection conn = DriverManager.getConnection(JDBC_URL, properties);
            conn.setAutoCommit(true); // 기본값을 명시적으로 설정
            
            // 성능 모니터링
            long connectionTime = System.currentTimeMillis() - startTime;
            totalConnectionTime += connectionTime;
            connectionCount++;
            
            System.out.println("✅ 직접 연결 성공 (연결 시간: " + connectionTime + "ms)");
            return conn;
            
        } catch (SQLException e) {
            System.err.println("❌ 데이터베이스 연결 실패: " + e.getMessage());
            System.err.println("연결 URL: " + JDBC_URL);
            System.err.println("사용자: " + USERNAME);
            throw new SQLException("데이터베이스 연결에 실패했습니다", e);
        }
    }
    
    /**
     * 연결 풀을 시뮬레이션한 연결 획득 (간단한 버전)
     */
    public static Connection getPooledConnection() throws SQLException {
        // 간단한 연결 풀 시뮬레이션
        // 실제로는 Apache DBCP나 HikariCP 같은 라이브러리 사용 권장
        return getConnectionDirect();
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
     * 연결 상태 상세 진단
     */
    public static void diagnoseConnection() {
        System.out.println("=== 데이터베이스 연결 진단 시작 ===");
        
        // 1. 드라이버 상태 확인
        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            System.out.println("✅ Oracle JDBC 드라이버 로드 성공");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ Oracle JDBC 드라이버 로드 실패: " + e.getMessage());
            return;
        }
        
        // 2. 연결 시도
        try (Connection conn = getConnection()) {
            System.out.println("✅ 데이터베이스 연결 성공");
            
            // 3. 연결 정보 출력
            DatabaseMetaData metaData = conn.getMetaData();
            System.out.println("=== 연결 정보 ===");
            System.out.println("제품명: " + metaData.getDatabaseProductName());
            System.out.println("제품버전: " + metaData.getDatabaseProductVersion());
            System.out.println("드라이버명: " + metaData.getDriverName());
            System.out.println("드라이버버전: " + metaData.getDriverVersion());
            System.out.println("URL: " + metaData.getURL());
            System.out.println("사용자: " + metaData.getUserName());
            
        } catch (SQLException e) {
            System.err.println("❌ 데이터베이스 연결 실패");
            System.err.println("에러 코드: " + e.getErrorCode());
            System.err.println("SQL 상태: " + e.getSQLState());
            System.err.println("에러 메시지: " + e.getMessage());
            
            // 에러 코드별 상세 분석
            analyzeSQLError(e);
        }
        
        System.out.println("=== 진단 완료 ===");
    }
    
    /**
     * SQL 에러 분석
     */
    private static void analyzeSQLError(SQLException e) {
        System.out.println("=== 에러 분석 ===");
        
        switch (e.getErrorCode()) {
            case 12541:
                System.out.println("💡 ORA-12541: TNS:no listener");
                System.out.println("   - 데이터베이스 리스너가 실행되지 않음");
                System.out.println("   - 데이터베이스 서버 상태 확인 필요");
                break;
            case 12505:
                System.out.println("💡 ORA-12505: TNS:listener does not currently know of SID");
                System.out.println("   - ORCL SID/서비스명을 찾을 수 없음");
                System.out.println("   - 데이터베이스 서비스명 확인 필요");
                break;
            case 1017:
                System.out.println("💡 ORA-01017: invalid username/password");
                System.out.println("   - 사용자명/비밀번호 오류");
                System.out.println("   - 계정 상태 및 권한 확인 필요");
                break;
            case 12514:
                System.out.println("💡 ORA-12514: TNS:listener does not currently know of service");
                System.out.println("   - 서비스명이 리스너에 등록되지 않음");
                System.out.println("   - 데이터베이스 서비스 등록 확인 필요");
                break;
            default:
                System.out.println("💡 일반적인 연결 문제");
                System.out.println("   - 네트워크 연결성 확인");
                System.out.println("   - 방화벽 설정 확인");
                System.out.println("   - 데이터베이스 서버 상태 확인");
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
     * 성능 통계 출력
     */
    public static void printPerformanceStats() {
        System.out.println("=== 성능 통계 ===");
        System.out.println("총 연결 수: " + connectionCount);
        if (connectionCount > 0) {
            System.out.println("평균 연결 시간: " + (totalConnectionTime / connectionCount) + "ms");
        }
        System.out.println("총 연결 시간: " + totalConnectionTime + "ms");
        System.out.println("=================");
    }
    
    /**
     * 연결 방식 정보 출력
     */
    public static String getConnectionMethod() {
        return "직접 연결 (JDBC DriverManager)";
    }
}
