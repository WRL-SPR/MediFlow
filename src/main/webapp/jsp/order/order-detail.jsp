<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Order, com.mediflow.model.OrderItem" %>
<%@ page import="java.util.List, java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta   charset="UTF-8">
    <title>Order Details</title>
    <link   rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
	<jsp:include page="..\common\header.jsp" />
    <div class="container">
        <%
            Order order = (Order) request.getAttribute("order");
            List<OrderItem> orderItems = (List<OrderItem>) request.getAttribute("orderItems");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            NumberFormat nf = NumberFormat.getCurrencyInstance(new java.util.Locale("ko", "KR"));
        %>
        <h2>Order Details</h2>
        <div>
            <strong>Order No:</strong> <%= order != null ? order.getOrderNumber() : "" %><br>
            <strong>Supplier Code:</strong> <%= order != null && order.getSupplierCode() != null ? order.getSupplierCode() : order.getSupplierId() %><br>
            <strong>Order Date:</strong> <%= order != null && order.getOrderDate() != null ? sdf.format(order.getOrderDate()) : "" %><br>
            <strong>Total Amount:</strong> <%= order != null && order.getTotalAmount() != null ? nf.format(order.getTotalAmount()) : "" %><br>
            <strong>Notes:</strong> <%= order != null && order.getOrderNotes() != null ? order.getOrderNotes() : "" %><br>
        </div>
        
        <h3>Order Items</h3>
        <%
            if (orderItems == null || orderItems.isEmpty()) {
        %>
            <p>No order items found.</p> <%-- 디버깅: 항목 없음 메시지 --%>
        <%
            } else {
        %>
        <table>
            <thead>
                <tr>
                    <th>Item Name</th>
                    <th>Item Code</th>
                    <th>Ordered Qty</th>
                    <th>Received Qty</th>
                    <th>Unit Price</th>
                    <th>Line Total</th>
                </tr>
            </thead>
            <tbody>
                <%
                    
                        for (OrderItem item : orderItems) {
                %>
                    <tr>
                        <td><%= item.getItemName() %></td>
                        <td><%= item.getItemCode() %></td>
                        <td><%= item.getOrderedQuantity() != null ? item.getOrderedQuantity() : "" %></td>
                        <td><%= item.getReceivedQuantity() != null ? item.getReceivedQuantity() : "" %></td>
                        <td><%= nf.format(item.getUnitPrice()) %></td>
                        <td><%= nf.format(item.getLineTotal()) %></td>
                    </tr>
                <%
                        
                    }
                %>
            </tbody>
        </table>
         <%
                        
                    }
                %>
        <p>
            <a href="<%= request.getContextPath() %>/order?action=list" class="btn">Back to List</a>
        </p>
    </div>
    <jsp:include page="..\common\footer.jsp" />
</body>
</html>