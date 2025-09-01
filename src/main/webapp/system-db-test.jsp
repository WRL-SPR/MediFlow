<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow 전체 시스템 DB 연동 테스트</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; margin: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .test-section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .success { border-color: #28a745; background: #d4edda; }
        .error { border-color: #dc3545; background: #f8d7da; }
        .warning { border-color: #ffc107; background: #fff3cd; }
        .info { border-color: #17a2b8; background: #d1ecf1; }
        .module-test { background: #f8f9fa; padding: 15px; border-radius: 5px; margin: 10px 0; }
        .table-result { width: 100%; border-collapse: collapse; margin: 10px 0; }
        .table-result th, .table-result td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        .table-result th { background: #e9ecef; }
        .btn { padding: 10px 20px; margin: 5px; border: none; border-radius: 5px; cursor: pointer; }
        .btn-primary { background: #007bff; color: white; }
        .btn-success { background: #28a745; color: white; }
        .btn-warning { background: #ffc107; color: black; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔧 MediFlow 전체 시스템 DB 연동 테스트</h1>
        
        <div class="test-section info">
            <h3>📋 테스트 모듈</h3>
            <ul>
                <li><strong>👥 직원 관리</strong>: employees, departments, positions 테이블</li>
                <li><strong>📦 주문 관리</strong>: orders, order_items 테이블</li>
                <li><strong>📊 재고 관리</strong>: inventory, items, suppliers 테이블</li>
                <li><strong>💰 급여 관리</strong>: payrolls 테이블</li>
            </ul>
        </div>

        <div class="test-section">
            <h3>🚀 전체 시스템 테스트</h3>
            <button class="btn btn-primary" onclick="runAllTests()">전체 테스트 실행</button>
            <button class="btn btn-success" onclick="location.reload()">페이지 새로고침</button>
            <div id="testResults"></div>
        </div>

        <%
        // DB 연결 정보
        String jdbcUrl = "jdbc:oracle:thin:@1.220.247.78:1522:ORCL";
        String username = "project2_2504_team1";
        String password = "1234";
        
        Connection conn = null;
        try {
            // JDBC 드라이버 로드
            Class.forName("oracle.jdbc.driver.OracleDriver");
            
            // DB 연결
            conn = DriverManager.getConnection(jdbcUrl, username, password);
            
            out.println("<div class='test-section success'>");
            out.println("<h3>✅ 기본 DB 연결 성공</h3>");
            out.println("<p>데이터베이스: " + conn.getMetaData().getDatabaseProductName() + "</p>");
            out.println("<p>버전: " + conn.getMetaData().getDatabaseProductVersion() + "</p>");
            out.println("</div>");
            
            // 1. 직원 관리 모듈 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>👥 직원 관리 모듈 테스트</h3>");
            
            // employees 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM employees")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>employees 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        
                        if (count > 0) {
                            // 활성 직원 수 확인
                            try (PreparedStatement pstmt2 = conn.prepareStatement("SELECT COUNT(*) FROM employees WHERE is_active = 'Y'")) {
                                try (ResultSet rs2 = pstmt2.executeQuery()) {
                                    if (rs2.next()) {
                                        int activeCount = rs2.getInt(1);
                                        out.println("<p>활성 직원 수: <strong>" + activeCount + "</strong></p>");
                                    }
                                }
                            }
                        }
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ employees 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            // departments 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM departments")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>departments 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ departments 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            // positions 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM positions")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>positions 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ positions 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
            // 2. 주문 관리 모듈 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>📦 주문 관리 모듈 테스트</h3>");
            
            // orders 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM orders")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>orders 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ orders 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            // order_items 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM order_items")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>order_items 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ order_items 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
            // 3. 재고 관리 모듈 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>📊 재고 관리 모듈 테스트</h3>");
            
            // inventory 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM inventory")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>inventory 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ inventory 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            // items 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM items")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>items 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ items 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            // suppliers 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM suppliers")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>suppliers 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ suppliers 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
            // 4. 급여 관리 모듈 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>💰 급여 관리 모듈 테스트</h3>");
            
            // payrolls 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM payrolls")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>payrolls 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ payrolls 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
        } catch (ClassNotFoundException e) {
            out.println("<div class='test-section error'>");
            out.println("<h3>❌ JDBC 드라이버 오류</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("</div>");
        } catch (SQLException e) {
            out.println("<div class='test-section error'>");
            out.println("<h3>❌ 데이터베이스 연결 오류</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("</div>");
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    // 연결 종료 오류는 무시
                }
            }
        }
        %>
    </div>

    <script>
        function runAllTests() {
            const resultsDiv = document.getElementById('testResults');
            resultsDiv.innerHTML = '<p>🔄 전체 테스트 실행 중...</p>';
            
            // 페이지 새로고침으로 테스트 실행
            setTimeout(() => {
                location.reload();
            }, 1000);
        }
    </script>
</body>
</html>
