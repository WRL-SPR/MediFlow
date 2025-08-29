<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Order List</title>
    <link   rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    
    
    
    
</head>
<body>
 	<jsp:include page="..\common\header.jsp" />
    <div class="container">
        <%
            List<Order> orders = (List<Order>) request.getAttribute("orderList");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            NumberFormat nf = NumberFormat.getCurrencyInstance(new java.util.Locale("ko", "KR"));
        %>
        <h2>Order List</h2>
        <a href="<%= request.getContextPath() %>/order?action=form" class="btn">Create New Order</a>
        <a onclick="goToSupplierList()" class="btn">Supplier-list</a>
        <a href="<%= request.getContextPath() %>/test-orders.jsp" class="btn" style="background-color: #ff9800;">데이터 테스트</a>
        
        <!-- 디버깅 정보 -->
        <div style="background-color: #f0f0f0; padding: 10px; margin: 10px 0; border-radius: 5px;">
            <strong>디버깅 정보:</strong><br>
            orders 객체: <%= orders != null ? "존재함" : "null" %><br>
            orders 크기: <%= orders != null ? orders.size() : "N/A" %><br>
            요청 URI: <%= request.getRequestURI() %><br>
            컨텍스트 경로: <%= request.getContextPath() %>
        </div>
        
        <table>
            <thead>
                <tr>
                    <th>Order ID</th>
                    <th>Order No</th>
                    <th>Supplier Code</th>
                    <th>Total Amount</th>
                    <th>Order Date</th>
                    <th>Notes</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if (orders != null) {
                        for (Order order : orders) {
                %>
                    <tr>
                        <td><%= order.getOrderId() %></td>
                        <%-- <td><a href="<%= request.getContextPath() %>/order?action=detail&id=<%= order.getOrderId() %>"><%= order.getOrderNumber() %></a></td>  --%>
                        <td><%= order.getOrderNumber() %></td>
                        <td><%= order.getSupplierCode() != null ? order.getSupplierCode() : order.getSupplierId() %></td>
                        <td><%= order.getTotalAmount() != null ? nf.format(order.getTotalAmount()) : "" %></td>
                        <td><%= sdf.format(order.getOrderDate()) %></td>
                        <td><%= order.getOrderNotes() != null ? order.getOrderNotes() : "" %></td>
                        <td>
                            <a href="<%= request.getContextPath() %>/order?action=form&id=<%= order.getOrderId() %>">Edit</a>
                            / 
                            <a href="#" onclick="confirmDelete(<%= order.getOrderId() %>)">Delete</a>
                            
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
        
    </div>
    <jsp:include page="..\common\footer.jsp" />
    <script>
        function confirmDelete(orderId) {
            if (confirm("정말로 이 주문을 삭제하시겠습니까? 삭제된 데이터는 복구할 수 없습니다.")) {
                window.location.href = "<%= request.getContextPath() %>/order?action=delete&id=" + orderId;
            }
        }
      
        function goToSupplierList() {
            window.location.href = '<%= request.getContextPath() %>/supplier/supplier-list.jsp';
        }
    
    </script>
</body>
</html>