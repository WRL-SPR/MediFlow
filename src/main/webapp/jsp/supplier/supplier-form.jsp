<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Supplier" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta   charset="UTF-8">
    <title>Supplier Form</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>

<body>
	<jsp:include page="../common/header.jsp" />
    <div class="container">
        <% Supplier supplier = (Supplier) request.getAttribute("supplier"); %>
        <h2>Supplier Form</h2>
        <form action="<%= request.getContextPath() %>/supplier?action=save" method="post">
            <% if (supplier != null) { %>
                <input type="hidden" name="supplierId" value="<%= supplier.getSupplierId() %>">
            <% } %>
            
            <label for="supplierCode">Supplier Code:</label><br>
            <input type="text" id="supplierCode" name="supplierCode" 
            value="<%= (supplier != null) ? supplier.getSupplierCode() : "" %>" 
            required placeholder="필수"><br><br>
            
            <label for="supplierType">supplier type:</label><br>
            <select id="supplierType" name="supplierType">
                <option value="PHARMACEUTICAL" <%= (supplier != null && "PHARMACEUTICAL".equals(supplier.getSupplierType())) ? "selected" : "" %>>PHARMACEUTICAL</option>
                <option value="MEDICAL_DEVICE" <%= (supplier != null && "MEDICAL_DEVICE".equals(supplier.getSupplierType())) ? "selected" : "" %>>MEDICAL DEVICE</option>
                <option value="EQUIPMENT" <%= (supplier != null && "EQUIPMENT".equals(supplier.getSupplierType())) ? "selected" : "" %>>EQUIPMENT</option>
            </select><br><br>
            
            <label for="supplierName">Supplier Name:</label><br>
            <input type="text" id="supplierName" name="supplierName" value="<%= (supplier != null) ? supplier.getSupplierName() : "" %>" required placeholder="필수"><br><br>
            
            <label for="contactPerson">Contact Person:</label><br>
            <input type="text" id="contactPerson" name="contactPerson" value="<%= (supplier != null) ? supplier.getContactPerson() : "" %>"><br><br>
            
            <label for="phoneNumber">Phone Number:</label><br>
            <input type="tel" id="phoneNumber" name="phone" value="<%= (supplier != null) ? supplier.getPhone() : "" %>"><br><br>
            
            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email" value="<%= (supplier != null) ? supplier.getEmail() : "" %>"><br><br>
            
            <label for="address">Address:</label><br>
            <input type="text" id="address" name="address" value="<%= (supplier != null) ? supplier.getAddress() : "" %>"><br><br>

            <label for="creditRating">Credit Rating:</label><br>
            <select id="creditRating" name="creditRating">
                <option value="A" <%= (supplier != null && "A".equals(supplier.getCreditRating())) ? "selected" : "" %>>A</option>
                <option value="B" <%= (supplier != null && "B".equals(supplier.getCreditRating())) ? "selected" : "" %>>B</option>
                <option value="C" <%= (supplier != null && "C".equals(supplier.getCreditRating())) ? "selected" : "" %>>C</option>
                <option value="D" <%= (supplier != null && "D".equals(supplier.getCreditRating())) ? "selected" : "" %>>D</option>
            </select><br><br>
            
            <label for="paymentTerms">Payment Terms (days):</label><br>
            <input type="number" id="paymentTerms" name="paymentTerms" 
            value="<%= (supplier != null && supplier.getPaymentTerms() != null) ? supplier.getPaymentTerms() : 30 %>" 
            min="1" max="365"><br><br>
            
            <label for="deliveryDays">Delivery Days:</label><br>
            <input type="number" id="deliveryDays" name="deliveryDays" 
            value="<%= (supplier != null && supplier.getDeliveryDays() != null) ? supplier.getDeliveryDays() : 7 %>" 
            min="1" max="30"><br><br>
            
            <label for="isPreferred">Preferred Supplier:</label><br>
            <select id="isPreferred" name="isPreferred">
                <option value="Y" <%= (supplier != null && "Y".equals(supplier.getIsPreferred())) ? "selected" : "" %>>Yes</option>
                <option value="N" <%= (supplier != null && "N".equals(supplier.getIsPreferred())) ? "selected" : "" %>>No</option>
            </select><br><br>
            
            <label for="isActive">Active Status:</label><br>
            <select id="isActive" name="isActive">
                <option value="Y" <%= (supplier != null && "Y".equals(supplier.getIsActive())) ? "selected" : "" %>>Active</option>
                <option value="N" <%= (supplier != null && "N".equals(supplier.getIsActive())) ? "selected" : "" %>>Inactive</option>
            </select><br><br>
            
            <label for="notes">Notes:</label><br>
            <textarea id="notes" name="notes" rows="3" cols="50"><%= (supplier != null) ? supplier.getNotes() : "" %></textarea><br><br>
            
            <input type="submit" value="Save Supplier" class="btn">
        </form>
        <p>
            <a href="<%= request.getContextPath() %>/supplier?action=list">Cancel</a>
        </p>
    </div>
    <jsp:include page="../common/footer.jsp" />
</body>
</html>