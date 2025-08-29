<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.dao.OrderDAO" %>
<%@ page import="com.mediflow.model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.mediflow.util.DBUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>주문 데이터 테스트</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .container { max-width: 1200px; margin: 0 auto; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
        .error { color: red; }
        .success { color: green; }
        .info { color: blue; }
    </style>
</head>
<body>
    <div class="container">
        <h1>주문 데이터 테스트</h1>
        
        <h2>1. 데이터베이스 연결 테스트</h2>
        <%
            try (Connection conn = DBUtil.getConnection()) {
                out.println("<p class='success'>✅ 데이터베이스 연결 성공!</p>");
            } catch (Exception e) {
                out.println("<p class='error'>❌ 데이터베이스 연결 실패: " + e.getMessage() + "</p>");
            }
        %>
        
        <h2>2. orders 테이블 구조 확인</h2>
        <%
            try (Connection conn = DBUtil.getConnection()) {
                DatabaseMetaData metaData = conn.getMetaData();
                ResultSet columns = metaData.getColumns(null, null, "ORDERS", null);
                out.println("<table>");
                out.println("<tr><th>컬럼명</th><th>데이터 타입</th><th>크기</th><th>NULL 허용</th></tr>");
                while (columns.next()) {
                    String columnName = columns.getString("COLUMN_NAME");
                    String dataType = columns.getString("TYPE_NAME");
                    String columnSize = columns.getString("COLUMN_SIZE");
                    String isNullable = columns.getString("IS_NULLABLE");
                    out.println("<tr>");
                    out.println("<td>" + columnName + "</td>");
                    out.println("<td>" + dataType + "</td>");
                    out.println("<td>" + columnSize + "</td>");
                    out.println("<td>" + isNullable + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
            } catch (Exception e) {
                out.println("<p class='error'>❌ 테이블 구조 조회 실패: " + e.getMessage() + "</p>");
            }
        %>
        
        <h2>3. orders 테이블 데이터 개수 확인</h2>
        <%
            try (Connection conn = DBUtil.getConnection()) {
                String countSql = "SELECT COUNT(*) FROM orders";
                try (PreparedStatement pstmt = conn.prepareStatement(countSql);
                     ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int count = rs.getInt(1);
                        out.println("<p class='info'>📊 orders 테이블에 총 " + count + "개의 레코드가 있습니다.</p>");
                    }
                }
            } catch (Exception e) {
                out.println("<p class='error'>❌ 데이터 개수 조회 실패: " + e.getMessage() + "</p>");
            }
        %>
        
        <h2>4. orders 테이블 샘플 데이터 확인</h2>
        <%
            try (Connection conn = DBUtil.getConnection()) {
                String sampleSql = "SELECT * FROM orders ORDER BY order_date DESC";
                try (PreparedStatement pstmt = conn.prepareStatement(sampleSql);
                     ResultSet rs = pstmt.executeQuery()) {
                    
                    if (rs.next()) {
                        out.println("<table>");
                        out.println("<tr><th>Order ID</th><th>Order Number</th><th>Supplier ID</th><th>Order Date</th><th>Status</th></tr>");
                        
                        int rowCount = 0;
                        do {
                            if (rowCount >= 10) break; // 최대 10개만 표시
                            out.println("<tr>");
                            out.println("<td>" + rs.getLong("order_id") + "</td>");
                            out.println("<td>" + rs.getString("order_number") + "</td>");
                            out.println("<td>" + rs.getLong("supplier_id") + "</td>");
                            out.println("<td>" + rs.getDate("order_date") + "</td>");
                            out.println("<td>" + rs.getString("order_status") + "</td>");
                            out.println("</tr>");
                            rowCount++;
                        } while (rs.next());
                        
                        out.println("</table>");
                        
                        if (rowCount == 0) {
                            out.println("<p class='error'>❌ orders 테이블에 데이터가 없습니다.</p>");
                        }
                    } else {
                        out.println("<p class='error'>❌ orders 테이블에 데이터가 없습니다.</p>");
                    }
                }
            } catch (Exception e) {
                out.println("<p class='error'>❌ 샘플 데이터 조회 실패: " + e.getMessage() + "</p>");
            }
        %>
        
        <h2>5. OrderDAO 테스트</h2>
        <%
            try {
                OrderDAO orderDAO = new OrderDAO();
                List<Order> orders = orderDAO.getAllActiveOrders();
                out.println("<p class='success'>✅ OrderDAO.getAllActiveOrders() 성공!</p>");
                out.println("<p class='info'>📊 OrderDAO에서 가져온 주문 수: " + orders.size() + "개</p>");
                
                if (!orders.isEmpty()) {
                    out.println("<table>");
                    out.println("<tr><th>Order ID</th><th>Order Number</th><th>Supplier ID</th><th>Order Date</th><th>Status</th></tr>");
                    
                    for (Order order : orders) {
                        out.println("<tr>");
                        out.println("<td>" + order.getOrderId() + "</td>");
                        out.println("<td>" + order.getOrderNumber() + "</td>");
                        out.println("<td>" + order.getSupplierId() + "</td>");
                        out.println("<td>" + order.getOrderDate() + "</td>");
                        out.println("<td>" + order.getOrderStatus() + "</td>");
                        out.println("</tr>");
                    }
                    
                    out.println("</table>");
                }
            } catch (Exception e) {
                out.println("<p class='error'>❌ OrderDAO 테스트 실패: " + e.getMessage() + "</p>");
                e.printStackTrace();
            }
        %>
        
        <h2>6. 문제 해결 방법</h2>
        <div style="background-color: #f9f9f9; padding: 15px; border-left: 4px solid #2196F3;">
            <h3>데이터가 보이지 않는 경우:</h3>
            <ol>
                <li><strong>데이터베이스 연결 확인</strong>: 위의 연결 테스트가 성공하는지 확인</li>
                <li><strong>테이블 존재 확인</strong>: orders 테이블이 실제로 존재하는지 확인</li>
                <li><strong>데이터 존재 확인</strong>: orders 테이블에 실제 데이터가 있는지 확인</li>
                <li><strong>권한 확인</strong>: 데이터베이스 사용자가 orders 테이블에 대한 SELECT 권한을 가지고 있는지 확인</li>
                <li><strong>서블릿 매핑 확인</strong>: /order URL이 OrderServlet으로 제대로 매핑되어 있는지 확인</li>
            </ol>
        </div>
        
        <p><a href="<%= request.getContextPath() %>/order?action=list">← 주문 목록으로 돌아가기</a></p>
    </div>
</body>
</html>

