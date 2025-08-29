<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Supplier" %>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Supplier List</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
	<jsp:include page="../common/header.jsp" />
    <div class="container">
        <% List<Supplier> suppliers = (List<Supplier>) request.getAttribute("suppliers"); %>
        
        <%-- delete 가 참조 무결성으로 실패시 --%>
           <%
         
            String successMessage = request.getParameter("successMessage");
            String errorMessage = request.getParameter("errorMessage");
            
            
            if (successMessage != null && !successMessage.isEmpty()) {
        %>
            <%--  <div class="alert alert-success"><%= successMessage %></div>--%>
            <script>
	       		 alert("<%= successMessage %>");
	    	</script>
        <%
            }
            if (errorMessage != null && !errorMessage.isEmpty()) {
        %>
          <%--  <div class="alert alert-danger"><%= errorMessage %></div>--%>
          <script>
		        alert("<%= errorMessage %>");
	      </script>
        <%
            }
        %>
        <%-- delete 가 참조 무결성으로 실패시 , 여기까지--%>
        
        <h2>Supplier List</h2>
        <a href="<%= request.getContextPath() %>/supplier?action=form" class="btn">
        Create New Supplier</a>
        <table>
            <thead>
                <tr>
                    <th>Supplier ID</th>
                    <th>Supplier Code</th>
                    <th>Supplier Name</th>
                    <th>Contact Person</th>
                    <th>Phone Number</th>
                    <th>Email</th>
                    <th>Address</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if (suppliers != null) {
                        for (Supplier supplier : suppliers) {
                %>
                    <tr>
                        <td><%= supplier.getSupplierId() %></td>
                        <td><%= supplier.getSupplierCode() %></td>
                        <td><%= supplier.getSupplierName() %></td>
                        <td><%= supplier.getContactPerson() %></td>
                        <td><%= supplier.getPhone() %></td>
                        <td><%= supplier.getEmail() %></td>
                        <td><%= supplier.getAddress() %></td>
                        <td><%= supplier.getIsActive().equals("Y") ? "Active" : "Inactive" %></td>
                        <td>
                            <a href="<%= request.getContextPath() %>/supplier?action=form&id=<%= supplier.getSupplierId() %>">Edit</a>
                            /
                            <a href="#" onclick="confirmDelete(<%= supplier.getSupplierId() %>, '<%= supplier.getSupplierName() %>')">Delete</a>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
        
    </div>
    <jsp:include page="../common/footer.jsp" />
    
    <script>
    // 성능 최적화된 삭제 확인 함수
    function confirmDelete(supplierId, supplierName) {
        try {
            // 공급자 이름이 null이거나 undefined인 경우 처리
            const displayName = supplierName || '알 수 없는 공급자';
            
            if (confirm("정말로 '" + displayName + "' 공급자를 삭제하시겠습니까? 삭제된 데이터는 복구할 수 없습니다.")) {
                // URL 인코딩 처리
                const encodedName = encodeURIComponent(displayName);
                const deleteUrl = "<%= request.getContextPath() %>/supplier?action=delete&id=" + supplierId;
                
                // 페이지 이동
                window.location.href = deleteUrl;
            }
        } catch (error) {
            console.error('삭제 확인 중 오류 발생:', error);
            alert('삭제 처리 중 오류가 발생했습니다.');
        }
    }
    
    // 페이지 로드 완료 후 실행
    document.addEventListener('DOMContentLoaded', function() {
        console.log('Supplier List 페이지 로드 완료');
    });
    </script>
</body>
</html>