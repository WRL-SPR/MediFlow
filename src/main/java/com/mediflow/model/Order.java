package com.mediflow.model;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

/**
 * 주문 정보를 담는 모델 클래스
 */
public class Order {
    private Long orderId;
    private String orderNumber;
    private Long supplierId;      // Supplier 객체 대신 ID만 저장
    private Long departmentId;    // Department 객체 대신 ID만 저장
    private Long employeeId;      // Employee 객체 대신 ID만 저장
    private Date orderDate;
    private Date requiredDate;
    private Date promisedDate;
    private Date shippedDate;
    private Date deliveredDate;
    private String orderStatus;
    private String orderType;
    private String priority;
    private BigDecimal subtotalAmount;
    private BigDecimal taxAmount;
    private BigDecimal discountAmount;
    private BigDecimal totalAmount;
    private String currency;
    private BigDecimal exchangeRate;
    private String paymentMethod;
    private String paymentStatus;
    private Date paymentDate;
    private String deliveryAddress;
    private String specialInstructions;
    private String internalNotes;
    private String supplierInvoiceNumber;
    private String trackingNumber;
    private String isUrgent;
    private String isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 기본 생성자
    public Order() {}
    
    // 전체 매개변수 생성자
    public Order(Long orderId, String orderNumber, Long supplierId, Long departmentId, Long employeeId,
                Date orderDate, Date requiredDate, Date promisedDate, Date shippedDate, Date deliveredDate,
                String orderStatus, String orderType, String priority, BigDecimal subtotalAmount,
                BigDecimal taxAmount, BigDecimal discountAmount, BigDecimal totalAmount, String currency,
                BigDecimal exchangeRate, String paymentMethod, String paymentStatus, Date paymentDate,
                String deliveryAddress, String specialInstructions, String internalNotes,
                String supplierInvoiceNumber, String trackingNumber, String isUrgent, String isActive,
                Date createdDate, Date updatedDate, String createdBy, String updatedBy) {
        this.orderId = orderId;
        this.orderNumber = orderNumber;
        this.supplierId = supplierId;
        this.departmentId = departmentId;
        this.employeeId = employeeId;
        this.orderDate = orderDate;
        this.requiredDate = requiredDate;
        this.promisedDate = promisedDate;
        this.shippedDate = shippedDate;
        this.deliveredDate = deliveredDate;
        this.orderStatus = orderStatus;
        this.orderType = orderType;
        this.priority = priority;
        this.subtotalAmount = subtotalAmount;
        this.taxAmount = taxAmount;
        this.discountAmount = discountAmount;
        this.totalAmount = totalAmount;
        this.currency = currency;
        this.exchangeRate = exchangeRate;
        this.paymentMethod = paymentMethod;
        this.paymentStatus = paymentStatus;
        this.paymentDate = paymentDate;
        this.deliveryAddress = deliveryAddress;
        this.specialInstructions = specialInstructions;
        this.internalNotes = internalNotes;
        this.supplierInvoiceNumber = supplierInvoiceNumber;
        this.trackingNumber = trackingNumber;
        this.isUrgent = isUrgent;
        this.isActive = isActive;
        this.createdDate = createdDate;
        this.updatedDate = updatedDate;
        this.createdBy = createdBy;
        this.updatedBy = updatedBy;
    }
    
    // Getters and Setters
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    
    public String getOrderNumber() { return orderNumber; }
    public void setOrderNumber(String orderNumber) { this.orderNumber = orderNumber; }
    
    public Long getSupplierId() { return supplierId; }
    public void setSupplierId(Long supplierId) { this.supplierId = supplierId; }
    
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    
    public Long getEmployeeId() { return employeeId; }
    public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
    
    public Date getOrderDate() { return orderDate; }
    public void setOrderDate(Date orderDate) { this.orderDate = orderDate; }
    
    public Date getRequiredDate() { return requiredDate; }
    public void setRequiredDate(Date requiredDate) { this.requiredDate = requiredDate; }
    
    public Date getPromisedDate() { return promisedDate; }
    public void setPromisedDate(Date promisedDate) { this.promisedDate = promisedDate; }
    
    public Date getShippedDate() { return shippedDate; }
    public void setShippedDate(Date shippedDate) { this.shippedDate = shippedDate; }
    
    public Date getDeliveredDate() { return deliveredDate; }
    public void setDeliveredDate(Date deliveredDate) { this.deliveredDate = deliveredDate; }
    
    public String getOrderStatus() { return orderStatus; }
    public void setOrderStatus(String orderStatus) { this.orderStatus = orderStatus; }
    
    public String getOrderType() { return orderType; }
    public void setOrderType(String orderType) { this.orderType = orderType; }
    
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    
    public BigDecimal getSubtotalAmount() { return subtotalAmount; }
    public void setSubtotalAmount(BigDecimal subtotalAmount) { this.subtotalAmount = subtotalAmount; }
    
    public BigDecimal getTaxAmount() { return taxAmount; }
    public void setTaxAmount(BigDecimal taxAmount) { this.taxAmount = taxAmount; }
    
    public BigDecimal getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(BigDecimal discountAmount) { this.discountAmount = discountAmount; }
    
    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }
    
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    
    public BigDecimal getExchangeRate() { return exchangeRate; }
    public void setExchangeRate(BigDecimal exchangeRate) { this.exchangeRate = exchangeRate; }
    
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    
    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }
    
    public Date getPaymentDate() { return paymentDate; }
    public void setPaymentDate(Date paymentDate) { this.paymentDate = paymentDate; }
    
    public String getDeliveryAddress() { return deliveryAddress; }
    public void setDeliveryAddress(String deliveryAddress) { this.deliveryAddress = deliveryAddress; }
    
    public String getSpecialInstructions() { return specialInstructions; }
    public void setSpecialInstructions(String specialInstructions) { this.specialInstructions = specialInstructions; }
    
    public String getInternalNotes() { return internalNotes; }
    public void setInternalNotes(String internalNotes) { this.internalNotes = internalNotes; }
    
    public String getSupplierInvoiceNumber() { return supplierInvoiceNumber; }
    public void setSupplierInvoiceNumber(String supplierInvoiceNumber) { this.supplierInvoiceNumber = supplierInvoiceNumber; }
    
    public String getTrackingNumber() { return trackingNumber; }
    public void setTrackingNumber(String trackingNumber) { this.trackingNumber = trackingNumber; }
    
    public String getIsUrgent() { return isUrgent; }
    public void setIsUrgent(String isUrgent) { this.isUrgent = isUrgent; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }
    
    public Date getCreatedDate() { return createdDate; }
    public void setCreatedDate(Date createdDate) { this.createdDate = createdDate; }
    
    public Date getUpdatedDate() { return updatedDate; }
    public void setUpdatedDate(Date updatedDate) { this.updatedDate = updatedDate; }
    
    public String getCreatedBy() { return createdBy; }
    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }
    
    public String getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(String updatedBy) { this.updatedBy = updatedBy; }
    
    // 유틸리티 메서드
    public boolean isActive() {
        return "Y".equals(isActive);
    }
    
    public boolean isUrgent() {
        return "Y".equals(isUrgent);
    }
    
    public String getOrderStatusDisplay() {
        switch (orderStatus) {
            case "PENDING": return "대기중";
            case "APPROVED": return "승인됨";
            case "PROCESSING": return "처리중";
            case "SHIPPED": return "배송됨";
            case "DELIVERED": return "배달됨";
            case "COMPLETED": return "완료";
            case "CANCELLED": return "취소됨";
            default: return orderStatus;
        }
    }
    
    public String getOrderTypeDisplay() {
        switch (orderType) {
            case "REGULAR": return "일반";
            case "URGENT": return "긴급";
            case "BULK": return "대량";
            default: return orderType;
        }
    }
    
    public String getPriorityDisplay() {
        switch (priority) {
            case "LOW": return "낮음";
            case "NORMAL": return "보통";
            case "HIGH": return "높음";
            case "CRITICAL": return "긴급";
            default: return priority;
        }
    }
    
    public String getPaymentStatusDisplay() {
        switch (paymentStatus) {
            case "PENDING": return "대기중";
            case "PAID": return "결제됨";
            case "PARTIAL": return "부분결제";
            case "OVERDUE": return "연체";
            default: return paymentStatus;
        }
    }
    
    public boolean isOverdue() {
        if (requiredDate == null) return false;
        return new Date().after(requiredDate);
    }
    
    public boolean isDueSoon() {
        if (requiredDate == null) return false;
        long diffInMillies = requiredDate.getTime() - new Date().getTime();
        long diffInDays = diffInMillies / (1000L * 60 * 60 * 24);
        return diffInDays <= 3 && diffInDays >= 0;
    }
    
    // JSP에서 사용하는 메서드들 추가
    public String getOrderNotes() {
        // internalNotes와 specialInstructions를 결합
        StringBuilder notes = new StringBuilder();
        if (internalNotes != null && !internalNotes.trim().isEmpty()) {
            notes.append("내부메모: ").append(internalNotes);
        }
        if (specialInstructions != null && !specialInstructions.trim().isEmpty()) {
            if (notes.length() > 0) notes.append(" | ");
            notes.append("특별지시: ").append(specialInstructions);
        }
        return notes.length() > 0 ? notes.toString() : "메모 없음";
    }
    
    public String getSupplierCode() {
        // 실제로는 Supplier 객체를 조인해서 가져와야 하지만, 임시로 null 반환
        return null;
    }
    
    @Override
    public String toString() {
        return "Order{" +
                "orderId=" + orderId +
                ", orderNumber='" + orderNumber + '\'' +
                ", supplierId=" + supplierId +
                ", departmentId=" + departmentId +
                ", orderStatus='" + orderStatus + '\'' +
                ", totalAmount=" + totalAmount +
                ", isActive='" + isActive + '\'' +
                '}';
    }
}
