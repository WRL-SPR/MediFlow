<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow 재고/물품관리 DB 연동 테스트</title>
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
        <h1>🔧 MediFlow 재고/물품관리 DB 연동 테스트</h1>
        
        <div class="test-section info">
            <h3>📋 테스트 모듈</h3>
            <ul>
                <li><strong>📊 재고 관리</strong>: inventory, items 테이블</li>
                <li><strong>🏢 공급업체 관리</strong>: suppliers 테이블</li>
                <li><strong>📦 품목 관리</strong>: items, item_categories 테이블</li>
            </ul>
        </div>

        <div class="test-section">
            <h3>🚀 재고/물품관리 테스트</h3>
            <button class="btn btn-primary" onclick="runInventoryTests()">재고 테스트 실행</button>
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
            
            // 1. 재고 관리 모듈 테스트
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
                        
                        if (count > 0) {
                            // 재고 부족 품목 수 확인
                            try (PreparedStatement pstmt2 = conn.prepareStatement(
                                    "SELECT COUNT(*) FROM inventory WHERE current_stock <= min_stock")) {
                                try (ResultSet rs2 = pstmt2.executeQuery()) {
                                    if (rs2.next()) {
                                        int lowStockCount = rs2.getInt(1);
                                        out.println("<p>재고 부족 품목 수: <strong>" + lowStockCount + "</strong></p>");
                                    }
                                }
                            }
                        }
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
            
            out.println("</div>");
            
            // 2. 공급업체 관리 모듈 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>🏢 공급업체 관리 모듈 테스트</h3>");
            
            // suppliers 테이블
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM suppliers")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>suppliers 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        
                        if (count > 0) {
                            // 활성 공급업체 수 확인
                            try (PreparedStatement pstmt2 = conn.prepareStatement(
                                    "SELECT COUNT(*) FROM suppliers WHERE status = 'ACTIVE'")) {
                                try (ResultSet rs2 = pstmt2.executeQuery()) {
                                    if (rs2.next()) {
                                        int activeCount = rs2.getInt(1);
                                        out.println("<p>활성 공급업체 수: <strong>" + activeCount + "</strong></p>");
                                    }
                                }
                            }
                        }
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ suppliers 테이블 오류: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
            // 3. 품목 카테고리 테스트
            out.println("<div class='test-section'>");
            out.println("<h3>📦 품목 카테고리 테스트</h3>");
            
            // item_categories 테이블 (있다면)
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM item_categories")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<div class='module-test'>");
                        out.println("<h4>item_categories 테이블</h4>");
                        out.println("<p>총 레코드 수: <strong>" + count + "</strong></p>");
                        out.println("</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test warning'>⚠️ item_categories 테이블이 없습니다: " + e.getMessage() + "</div>");
            }
            
            out.println("</div>");
            
            // 4. 실제 데이터 샘플 조회
            out.println("<div class='test-section'>");
            out.println("<h3>🔍 실제 데이터 샘플</h3>");
            
            // inventory 테이블에서 샘플 데이터 조회
            try (PreparedStatement pstmt = conn.prepareStatement(
                    "SELECT i.inventory_id, i.current_stock, it.item_name, s.supplier_name " +
                    "FROM inventory i " +
                    "LEFT JOIN items it ON i.item_id = it.item_id " +
                    "LEFT JOIN suppliers s ON it.supplier_id = s.supplier_id " +
                    "WHERE ROWNUM <= 5")) {
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        out.println("<div class='module-test'>");
                        out.println("<h4>재고 데이터 샘플 (최대 5개)</h4>");
                        out.println("<table class='table-result'>");
                        out.println("<tr><th>재고ID</th><th>현재수량</th><th>품목명</th><th>공급업체</th></tr>");
                        
                        do {
                            out.println("<tr>");
                            out.println("<td>" + rs.getLong("inventory_id") + "</td>");
                            out.println("<td>" + rs.getInt("current_stock") + "</td>");
                            out.println("<td>" + (rs.getString("item_name") != null ? rs.getString("item_name") : "N/A") + "</td>");
                            out.println("<td>" + (rs.getString("supplier_name") != null ? rs.getString("supplier_name") : "N/A") + "</td>");
                            out.println("</tr>");
                        } while (rs.next());
                        
                        out.println("</table>");
                        out.println("</div>");
                    } else {
                        out.println("<div class='module-test warning'>⚠️ 재고 데이터가 없습니다.</div>");
                    }
                }
            } catch (SQLException e) {
                out.println("<div class='module-test error'>❌ 재고 데이터 샘플 조회 오류: " + e.getMessage() + "</div>");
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
        function runInventoryTests() {
            const resultsDiv = document.getElementById('testResults');
            resultsDiv.innerHTML = '<p>🔄 재고 테스트 실행 중...</p>';
            
            // 페이지 새로고침으로 테스트 실행
            setTimeout(() => {
                location.reload();
            }, 1000);
        }
    </script>
</body>
</html>
