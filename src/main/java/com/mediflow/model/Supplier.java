package com.mediflow.model;

import java.util.Date;

/**
 * 공급업체 모델 클래스
 * 새로운 DB 구조에 맞게 재구성
 */
public class Supplier {
    private Long supplierId;
    private String supplierCode;
    private String supplierName;
    private String supplierType;
    private String businessNumber;
    private String contactPerson;
    private String phone;
    private String email;
    private String fax;
    private String address;
    private String website;
    private String bankAccount;
    private String taxNumber;
    private String creditRating;
    private Integer paymentTerms;
    private Integer deliveryDays;
    private Double minimumOrderAmount;
    private Double discountRate;
    private String isPreferred;
    private String isActive;
    private String status;  // 공급업체 상태 (ACTIVE, INACTIVE, SUSPENDED, BLACKLISTED)
    private Date contractStartDate;
    private Date contractEndDate;
    private String notes;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 생성자
    public Supplier() {}
    
    public Supplier(String supplierCode, String supplierName, String supplierType) {
        this.supplierCode = supplierCode;
        this.supplierName = supplierName;
        this.supplierType = supplierType;
        this.isActive = "Y";
        this.status = "ACTIVE";
        this.isPreferred = "N";
        this.creditRating = "B";
        this.paymentTerms = 30;
        this.deliveryDays = 7;
        this.minimumOrderAmount = 0.0;
        this.discountRate = 0.0;
        this.createdDate = new Date();
        this.updatedDate = new Date();
        this.createdBy = "SYSTEM";
    }
    
    // Getter/Setter 메서드들
    public Long getSupplierId() { return supplierId; }
    public void setSupplierId(Long supplierId) { this.supplierId = supplierId; }
    
    public String getSupplierCode() { return supplierCode; }
    public void setSupplierCode(String supplierCode) { this.supplierCode = supplierCode; }
    
    public String getSupplierName() { return supplierName; }
    public void setSupplierName(String supplierName) { this.supplierName = supplierName; }
    
    public String getSupplierType() { return supplierType; }
    public void setSupplierType(String supplierType) { this.supplierType = supplierType; }
    
    public String getBusinessNumber() { return businessNumber; }
    public void setBusinessNumber(String businessNumber) { this.businessNumber = businessNumber; }
    
    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getFax() { return fax; }
    public void setFax(String fax) { this.fax = fax; }
    
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    
    public String getWebsite() { return website; }
    public void setWebsite(String website) { this.website = website; }
    
    public String getBankAccount() { return bankAccount; }
    public void setBankAccount(String bankAccount) { this.bankAccount = bankAccount; }
    
    public String getTaxNumber() { return taxNumber; }
    public void setTaxNumber(String taxNumber) { this.taxNumber = taxNumber; }
    
    public String getCreditRating() { return creditRating; }
    public void setCreditRating(String creditRating) { this.creditRating = creditRating; }
    
    public Integer getPaymentTerms() { return paymentTerms; }
    public void setPaymentTerms(Integer paymentTerms) { this.paymentTerms = paymentTerms; }
    
    public Integer getDeliveryDays() { return deliveryDays; }
    public void setDeliveryDays(Integer deliveryDays) { this.deliveryDays = deliveryDays; }
    
    public Double getMinimumOrderAmount() { return minimumOrderAmount; }
    public void setMinimumOrderAmount(Double minimumOrderAmount) { this.minimumOrderAmount = minimumOrderAmount; }
    
    public Double getDiscountRate() { return discountRate; }
    public void setDiscountRate(Double discountRate) { this.discountRate = discountRate; }
    
    public String getIsPreferred() { return isPreferred; }
    public void setIsPreferred(String isPreferred) { this.isPreferred = isPreferred; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public Date getContractStartDate() { return contractStartDate; }
    public void setContractStartDate(Date contractStartDate) { this.contractStartDate = contractStartDate; }
    
    public Date getContractEndDate() { return contractEndDate; }
    public void setContractEndDate(Date contractEndDate) { this.contractEndDate = contractEndDate; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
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
    
    public void setActive(boolean active) {
        this.isActive = active ? "Y" : "N";
    }
    
    public boolean isPreferred() {
        return "Y".equals(isPreferred);
    }
    
    public void setPreferred(boolean preferred) {
        this.isPreferred = preferred ? "Y" : "N";
    }
    
    public String getDisplayName() {
        return supplierName != null ? supplierName : supplierCode;
    }
    
    public String getSupplierTypeDisplay() {
        if (supplierType == null) return "";
        switch (supplierType) {
            case "PHARMACEUTICAL": return "제약";
            case "MEDICAL_DEVICE": return "의료기기";
            case "CONSUMABLE": return "소모품";
            case "EQUIPMENT": return "장비";
            case "OTHER": return "기타";
            default: return supplierType;
        }
    }
    
    public String getStatusDisplay() {
        if (status == null) return "";
        switch (status) {
            case "ACTIVE": return "활성";
            case "INACTIVE": return "비활성";
            case "SUSPENDED": return "일시정지";
            case "BLACKLISTED": return "블랙리스트";
            default: return status;
        }
    }
    
    @Override
    public String toString() {
        return "Supplier{supplierId=" + supplierId + ", supplierCode='" + supplierCode + "', supplierName='" + supplierName + "'}";
    }
}
