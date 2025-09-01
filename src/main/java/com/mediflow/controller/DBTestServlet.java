package com.mediflow.controller;

import com.mediflow.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

@WebServlet("/db-test")
public class DBTestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        resp.setContentType("text/html; charset=UTF-8");
        String action = req.getParameter("action");
        
        switch (action != null ? action : "") {
            case "driver" -> testDriver(resp);
            case "connection" -> testConnection(resp);
            case "tables" -> testTables(resp);
            case "queries" -> testQueries(resp);
            default -> resp.getWriter().write("<div class='result info'>테스트를 선택해주세요.</div>");
        }
    }
    
    private void testDriver(HttpServletResponse resp) throws IOException {
        StringBuilder result = new StringBuilder();
        result.append("<h3>🔌 JDBC 드라이버 테스트</h3>");
        
        try {
            // 1. Oracle JDBC 드라이버 클래스 존재 확인
            result.append("<div class='result info'>1. Oracle JDBC 드라이버 클래스 확인...</div>");
            try {
                Class.forName("oracle.jdbc.driver.OracleDriver");
                result.append("<div class='result success'>✅ Oracle JDBC 드라이버 클래스 로드 성공</div>");
            } catch (ClassNotFoundException e) {
                result.append("<div class='result error'>❌ Oracle JDBC 드라이버 클래스 로드 실패: " + e.getMessage() + "</div>");
                result.append("<div class='result warning'>💡 해결방법: ojdbc8.jar이 WEB-INF/lib 폴더에 있는지 확인하세요.</div>");
                return;
            }
            
            // 2. 드라이버 인스턴스 생성 테스트
            result.append("<div class='result info'>2. 드라이버 인스턴스 생성 테스트...</div>");
            try {
                java.sql.Driver driver = new oracle.jdbc.driver.OracleDriver();
                result.append("<div class='result success'>✅ Oracle JDBC 드라이버 인스턴스 생성 성공</div>");
                result.append("<div class='result info'>드라이버 버전: " + driver.getMajorVersion() + "." + driver.getMinorVersion() + "</div>");
            } catch (Exception e) {
                result.append("<div class='result error'>❌ 드라이버 인스턴스 생성 실패: " + e.getMessage() + "</div>");
            }
            
            // 3. 클래스패스 확인
            result.append("<div class='result info'>3. 클래스패스 확인...</div>");
            String classPath = System.getProperty("java.class.path");
            if (classPath.contains("ojdbc")) {
                result.append("<div class='result success'>✅ ojdbc 드라이버가 클래스패스에 포함됨</div>");
            } else {
                result.append("<div class='result warning'>⚠️ ojdbc 드라이버가 클래스패스에 포함되지 않음</div>");
            }
            
        } catch (Exception e) {
            result.append("<div class='result error'>❌ 예상치 못한 오류: " + e.getMessage() + "</div>");
        }
        
        resp.getWriter().write(result.toString());
    }
    
    private void testConnection(HttpServletResponse resp) throws IOException {
        StringBuilder result = new StringBuilder();
        result.append("<h3>🔌 DB 연결 테스트</h3>");
        
        try {
            // 1. JDBC 드라이버 로드 테스트
            result.append("<div class='result info'>1. JDBC 드라이버 로드 테스트...</div>");
            try {
                Class.forName("oracle.jdbc.driver.OracleDriver");
                result.append("<div class='result success'>✅ Oracle JDBC 드라이버 로드 성공</div>");
            } catch (ClassNotFoundException e) {
                result.append("<div class='result error'>❌ Oracle JDBC 드라이버 로드 실패: " + e.getMessage() + "</div>");
                return;
            }
            
            // 2. DB 연결 테스트
            result.append("<div class='result info'>2. 데이터베이스 연결 테스트...</div>");
            try (Connection conn = DBUtil.getConnection()) {
                result.append("<div class='result success'>✅ 데이터베이스 연결 성공</div>");
                
                // 3. 연결 정보 출력
                DatabaseMetaData metaData = conn.getMetaData();
                result.append("<div class='result info'>");
                result.append("<strong>연결 정보:</strong><br>");
                result.append("제품명: ").append(metaData.getDatabaseProductName()).append("<br>");
                result.append("제품버전: ").append(metaData.getDatabaseProductVersion()).append("<br>");
                result.append("드라이버명: ").append(metaData.getDriverName()).append("<br>");
                result.append("사용자: ").append(metaData.getUserName());
                result.append("</div>");
                
            } catch (SQLException e) {
                result.append("<div class='result error'>❌ 데이터베이스 연결 실패: " + e.getMessage() + "</div>");
                return;
            }
            
        } catch (Exception e) {
            result.append("<div class='result error'>❌ 예상치 못한 오류: " + e.getMessage() + "</div>");
        }
        
        resp.getWriter().write(result.toString());
    }
    
    private void testTables(HttpServletResponse resp) throws IOException {
        StringBuilder result = new StringBuilder();
        result.append("<h3>📊 테이블 존재 여부 테스트</h3>");
        
        try (Connection conn = DBUtil.getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            String[] tableNames = {"USERS", "EMPLOYEES", "DEPARTMENTS", "POSITIONS", "INVENTORY", "ORDERS"};
            
            result.append("<div class='result info'>테이블 목록 확인 중...</div>");
            
            for (String tableName : tableNames) {
                try (ResultSet rs = metaData.getTables(null, null, tableName, new String[]{"TABLE"})) {
                    if (rs.next()) {
                        result.append("<div class='result success'>✅ ").append(tableName).append(" 테이블 존재</div>");
                    } else {
                        result.append("<div class='result error'>❌ ").append(tableName).append(" 테이블 없음</div>");
                    }
                }
            }
            
        } catch (SQLException e) {
            result.append("<div class='result error'>❌ 테이블 테스트 실패: " + e.getMessage() + "</div>");
        }
        
        resp.getWriter().write(result.toString());
    }
    
    private void testQueries(HttpServletResponse resp) throws IOException {
        StringBuilder result = new StringBuilder();
        result.append("<h3>🔍 기본 쿼리 테스트</h3>");
        
        try (Connection conn = DBUtil.getConnection()) {
            
            // 1. 사용자 수 조회
            result.append("<div class='result info'>1. 사용자 수 조회...</div>");
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM users")) {
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    int userCount = rs.getInt(1);
                    result.append("<div class='result success'>✅ 사용자 수: ").append(userCount).append("명</div>");
                }
            } catch (SQLException e) {
                result.append("<div class='result error'>❌ 사용자 수 조회 실패: ").append(e.getMessage()).append("</div>");
            }
            
            // 2. 직원 수 조회
            result.append("<div class='result info'>2. 직원 수 조회...</div>");
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM employees")) {
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    int empCount = rs.getInt(1);
                    result.append("<div class='result success'>✅ 직원 수: ").append(empCount).append("명</div>");
                }
            } catch (SQLException e) {
                result.append("<div class='result error'>❌ 직원 수 조회 실패: ").append(e.getMessage()).append("</div>");
            }
            
            // 3. 부서 목록 조회
            result.append("<div class='result info'>3. 부서 목록 조회...</div>");
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT dept_name FROM departments")) {
                ResultSet rs = pstmt.executeQuery();
                StringBuilder deptList = new StringBuilder();
                while (rs.next()) {
                    if (deptList.length() > 0) deptList.append(", ");
                    deptList.append(rs.getString("dept_name"));
                }
                if (deptList.length() > 0) {
                    result.append("<div class='result success'>✅ 부서 목록: ").append(deptList.toString()).append("</div>");
                } else {
                    result.append("<div class='result info'>ℹ️ 부서가 없습니다.</div>");
                }
            } catch (SQLException e) {
                result.append("<div class='result error'>❌ 부서 목록 조회 실패: ").append(e.getMessage()).append("</div>");
            }
            
        } catch (SQLException e) {
            result.append("<div class='result error'>❌ 쿼리 테스트 실패: " + e.getMessage() + "</div>");
        }
        
        resp.getWriter().write(result.toString());
    }
}
