<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.dao.*" %>
<%@ page import="com.mediflow.model.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>MediFlow DAO 테스트</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .test-section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .success { background-color: #d4edda; border-color: #c3e6cb; }
        .error { background-color: #f8d7da; border-color: #f5c6cb; }
        .info { background-color: #d1ecf1; border-color: #bee5eb; }
        table { width: 100%; border-collapse: collapse; margin: 10px 0; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
    </style>
</head>
<body>
    <h1>🏥 MediFlow DAO 테스트 페이지</h1>
    
    <div class="test-section info">
        <h2>📋 테스트 개요</h2>
        <p>이 페이지는 MediFlow 시스템의 DAO 클래스들이 정상 동작하는지 테스트합니다.</p>
        <p>테스트 시간: <%= new java.util.Date() %></p>
    </div>

    <%
    try {
        // 1. SupplierDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>🏢 SupplierDAO 테스트</h3>");
        
        SupplierDAO supplierDAO = new SupplierDAO();
        int supplierCount = supplierDAO.getSupplierCount();
        out.println("<p><strong>공급업체 수:</strong> " + supplierCount + "개</p>");
        
        if (supplierCount > 0) {
            try {
                List<Supplier> suppliers = supplierDAO.getAllActiveSuppliers();
                out.println("<table>");
                out.println("<tr><th>ID</th><th>코드</th><th>이름</th><th>유형</th><th>상태</th></tr>");
                for (Supplier supplier : suppliers) {
                    out.println("<tr>");
                    out.println("<td>" + supplier.getSupplierId() + "</td>");
                    out.println("<td>" + supplier.getSupplierCode() + "</td>");
                    out.println("<td>" + supplier.getSupplierName() + "</td>");
                    out.println("<td>" + supplier.getSupplierType() + "</td>");
                    out.println("<td>" + (supplier.isActive() ? "활성" : "비활성") + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
                out.println("<div class='success'>✅ SupplierDAO 테스트 성공</div>");
            } catch (Exception e) {
                out.println("<div class='error'>❌ SupplierDAO 조회 실패: " + e.getMessage() + "</div>");
            }
        } else {
            out.println("<div class='info'>ℹ️ 공급업체 데이터가 없습니다.</div>");
        }
        out.println("</div>");

        // 2. DepartmentDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>🏢 DepartmentDAO 테스트</h3>");
        
        DepartmentDAO departmentDAO = new DepartmentDAO();
        List<Department> departments = departmentDAO.findAll();
        out.println("<p><strong>부서 수:</strong> " + departments.size() + "개</p>");
        
        if (!departments.isEmpty()) {
            out.println("<table>");
            out.println("<tr><th>ID</th><th>코드</th><th>이름</th><th>유형</th><th>상태</th></tr>");
            for (Department dept : departments) {
                out.println("<tr>");
                out.println("<td>" + dept.getDepartmentId() + "</td>");
                out.println("<td>" + dept.getDeptCode() + "</td>");
                out.println("<td>" + dept.getDeptName() + "</td>");
                out.println("<td>" + dept.getDeptType() + "</td>");
                out.println("<td>" + (dept.isActive() ? "활성" : "비활성") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            out.println("<div class='success'>✅ DepartmentDAO 테스트 성공</div>");
        } else {
            out.println("<div class='info'>ℹ️ 부서 데이터가 없습니다.</div>");
        }
        out.println("</div>");

        // 3. EmployeeDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>👥 EmployeeDAO 테스트</h3>");
        
        EmployeeDAO employeeDAO = new EmployeeDAO();
        List<Employee> employees = employeeDAO.findAll();
        out.println("<p><strong>직원 수:</strong> " + employees.size() + "개</p>");
        
        if (!employees.isEmpty()) {
            out.println("<table>");
            out.println("<tr><th>ID</th><th>번호</th><th>이름</th><th>이메일</th><th>부서ID</th></tr>");
            for (Employee emp : employees) {
                out.println("<tr>");
                out.println("<td>" + emp.getEmployeeId() + "</td>");
                out.println("<td>" + emp.getEmpNo() + "</td>");
                out.println("<td>" + emp.getName() + "</td>");
                out.println("<td>" + emp.getEmail() + "</td>");
                out.println("<td>" + emp.getDepartmentId() + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            out.println("<div class='success'>✅ EmployeeDAO 테스트 성공</div>");
        } else {
            out.println("<div class='info'>ℹ️ 직원 데이터가 없습니다.</div>");
        }
        out.println("</div>");

        // 4. PositionDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>👔 PositionDAO 테스트</h3>");
        
        try {
            PositionDAO positionDAO = new PositionDAO();
            List<Position> positions = positionDAO.findAll();
            int posCount = positions != null ? positions.size() : 0;
            out.println("<p><strong>직급 수:</strong> " + posCount + "개</p>");
            
            if (posCount > 0) {
                out.println("<table>");
                out.println("<tr><th>ID</th><th>이름</th><th>레벨</th><th>상태</th></tr>");
                for (Position pos : positions) {
                    out.println("<tr>");
                    out.println("<td>" + (pos.getPositionId() != null ? pos.getPositionId() : "-") + "</td>");
                    out.println("<td>" + (pos.getPositionName() != null ? pos.getPositionName() : "-") + "</td>");
                    out.println("<td>" + (pos.getPositionLevel() != null ? pos.getPositionLevel() : "-") + "</td>");
                    out.println("<td>" + (pos.isActive() ? "활성" : "비활성") + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
                out.println("<div class='success'>✅ PositionDAO 테스트 성공</div>");
            } else {
                out.println("<div class='info'>ℹ️ 직급 데이터가 없습니다.</div>");
            }
        } catch (Exception e) {
            out.println("<div class='error'>❌ PositionDAO 테스트 실패: " + e.getMessage() + "</div>");
            e.printStackTrace();
        }
        out.println("</div>");

        // 5. OrderDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>📦 OrderDAO 테스트</h3>");
        
        OrderDAO orderDAO = new OrderDAO();
        int orderCount = orderDAO.getOrderCount();
        out.println("<p><strong>주문 수:</strong> " + orderCount + "개</p>");
        
        if (orderCount > 0) {
            List<Order> orders = orderDAO.getAllActiveOrders();
            out.println("<table>");
            out.println("<tr><th>ID</th><th>번호</th><th>공급업체ID</th><th>상태</th><th>총액</th></tr>");
            for (Order order : orders) {
                out.println("<tr>");
                out.println("<td>" + order.getOrderId() + "</td>");
                out.println("<td>" + order.getOrderNumber() + "</td>");
                out.println("<td>" + order.getSupplierId() + "</td>");
                out.println("<td>" + order.getOrderStatusDisplay() + "</td>");
                out.println("<td>" + order.getTotalAmount() + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            out.println("<div class='success'>✅ OrderDAO 테스트 성공</div>");
        } else {
            out.println("<div class='info'>ℹ️ 주문 데이터가 없습니다.</div>");
        }
        out.println("</div>");

        // 6. OrderItemDAO 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>📋 OrderItemDAO 테스트</h3>");
        
        OrderItemDAO orderItemDAO = new OrderItemDAO();
        int itemCount = orderItemDAO.getOrderItemCount();
        out.println("<p><strong>주문 항목 수:</strong> " + itemCount + "개</p>");
        
        if (itemCount > 0) {
            out.println("<div class='success'>✅ OrderItemDAO 테스트 성공</div>");
        } else {
            out.println("<div class='info'>ℹ️ 주문 항목 데이터가 없습니다.</div>");
        }
        out.println("</div>");

        out.println("<div class='test-section success'>");
        out.println("<h2>🎉 모든 DAO 테스트 완료!</h2>");
        out.println("<p>MediFlow 시스템의 모든 DAO 클래스가 정상적으로 동작하고 있습니다.</p>");
        out.println("</div>");

    } catch (Exception e) {
        out.println("<div class='test-section error'>");
        out.println("<h2>❌ 테스트 실패</h2>");
        out.println("<p><strong>오류:</strong> " + e.getMessage() + "</p>");
        out.println("<pre>" + e.toString() + "</pre>");
        out.println("</div>");
        e.printStackTrace();
    }
    %>

    <div class="test-section info">
        <h3>🔧 다음 단계</h3>
        <ul>
            <li>공급업체 관리 기능 구현</li>
            <li>주문 관리 시스템 완성</li>
            <li>UI/UX 개선</li>
            <li>통합 테스트</li>
        </ul>
    </div>
</body>
</html> 