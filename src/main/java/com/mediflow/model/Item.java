package com.mediflow.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 품목 정보를 담는 모델 클래스
 * 재고 관리 시스템의 핵심 엔티티
 */
public class Item {
    private Long itemId;
    private String itemCode;
    private String itemName;
    private String itemCategory;
    private String itemDescription;
    private String manufacturer;
    private String modelNumber;
    private String batchLotNumber;
    private String unitOfMeasure;
    private BigDecimal currentQuantity;
    private BigDecimal minimumQuantity;
    private BigDecimal maximumQuantity;
    private BigDecimal reorderPoint;
    private BigDecimal unitPrice;
    private BigDecimal costPrice;
    private String supplierCode;
    private String storageLocation;
    private String storageConditions;
    private String handlingInstructions;
    private String regulatoryInfo;
    private String isControlledSubstance;
    private String requiresPrescription;
    private String isHazardous;
    private Integer shelfLifeDays;
    private Date expiryDate;
    private String itemStatus;
    private String qualityStatus;
    private String notes;
    private String isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 기본 생성자
    public Item() {}
    
    // 주요 매개변수 생성자
    public Item(String itemCode, String itemName, String itemCategory) {
        this.itemCode = itemCode;
        this.itemName = itemName;
        this.itemCategory = itemCategory;
        this.currentQuantity = BigDecimal.ZERO;
        this.minimumQuantity = BigDecimal.ZERO;
        this.maximumQuantity = BigDecimal.valueOf(1000);
        this.reorderPoint = BigDecimal.valueOf(10);
        this.unitPrice = BigDecimal.ZERO;
        this.costPrice = BigDecimal.ZERO;
        this.unitOfMeasure = "EA";
        this.itemStatus = "ACTIVE";
        this.qualityStatus = "GOOD";
        this.isActive = "Y";
        this.createdDate = new Date();
        this.updatedDate = new Date();
        this.createdBy = "SYSTEM";
    }
    
    // Getters and Setters
    public Long getItemId() { return itemId; }
    public void setItemId(Long itemId) { this.itemId = itemId; }
    
    public String getItemCode() { return itemCode; }
    public void setItemCode(String itemCode) { this.itemCode = itemCode; }
    
    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }
    
    public String getItemCategory() { return itemCategory; }
    public void setItemCategory(String itemCategory) { this.itemCategory = itemCategory; }
    
    public String getItemDescription() { return itemDescription; }
    public void setItemDescription(String itemDescription) { this.itemDescription = itemDescription; }
    
    public String getManufacturer() { return manufacturer; }
    public void setManufacturer(String manufacturer) { this.manufacturer = manufacturer; }
    
    public String getModelNumber() { return modelNumber; }
    public void setModelNumber(String modelNumber) { this.modelNumber = modelNumber; }
    
    public String getBatchLotNumber() { return batchLotNumber; }
    public void setBatchLotNumber(String batchLotNumber) { this.batchLotNumber = batchLotNumber; }
    
    public String getUnitOfMeasure() { return unitOfMeasure; }
    public void setUnitOfMeasure(String unitOfMeasure) { this.unitOfMeasure = unitOfMeasure; }
    
    public BigDecimal getCurrentQuantity() { return currentQuantity; }
    public void setCurrentQuantity(BigDecimal currentQuantity) { this.currentQuantity = currentQuantity; }
    
    public BigDecimal getMinimumQuantity() { return minimumQuantity; }
    public void setMinimumQuantity(BigDecimal minimumQuantity) { this.minimumQuantity = minimumQuantity; }
    
    public BigDecimal getMaximumQuantity() { return maximumQuantity; }
    public void setMaximumQuantity(BigDecimal maximumQuantity) { this.maximumQuantity = maximumQuantity; }
    
    public BigDecimal getReorderPoint() { return reorderPoint; }
    public void setReorderPoint(BigDecimal reorderPoint) { this.reorderPoint = reorderPoint; }
    
    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
    
    public BigDecimal getCostPrice() { return costPrice; }
    public void setCostPrice(BigDecimal costPrice) { this.costPrice = costPrice; }
    
    public BigDecimal getUnitCost() { return costPrice; } // getUnitCost()는 getCostPrice()와 동일
    
    public String getSupplierCode() { return supplierCode; }
    public void setSupplierCode(String supplierCode) { this.supplierCode = supplierCode; }
    
    public String getStorageLocation() { return storageLocation; }
    public void setStorageLocation(String storageLocation) { this.storageLocation = storageLocation; }
    
    public String getStorageConditions() { return storageConditions; }
    public void setStorageConditions(String storageConditions) { this.storageConditions = storageConditions; }
    
    public String getHandlingInstructions() { return handlingInstructions; }
    public void setHandlingInstructions(String handlingInstructions) { this.handlingInstructions = handlingInstructions; }
    
    public String getRegulatoryInfo() { return regulatoryInfo; }
    public void setRegulatoryInfo(String regulatoryInfo) { this.regulatoryInfo = regulatoryInfo; }
    
    public String getIsControlledSubstance() { return isControlledSubstance; }
    public void setIsControlledSubstance(String isControlledSubstance) { this.isControlledSubstance = isControlledSubstance; }
    
    public String getRequiresPrescription() { return requiresPrescription; }
    public void setRequiresPrescription(String requiresPrescription) { this.requiresPrescription = requiresPrescription; }
    
    public String getIsHazardous() { return isHazardous; }
    public void setIsHazardous(String isHazardous) { this.isHazardous = isHazardous; }
    
    public Integer getShelfLifeDays() { return shelfLifeDays; }
    public void setShelfLifeDays(Integer shelfLifeDays) { this.shelfLifeDays = shelfLifeDays; }
    
    public Date getExpiryDate() { return expiryDate; }
    public void setExpiryDate(Date expiryDate) { this.expiryDate = expiryDate; }
    
    public String getItemStatus() { return itemStatus; }
    public void setItemStatus(String itemStatus) { this.itemStatus = itemStatus; }
    
    public String getQualityStatus() { return qualityStatus; }
    public void setQualityStatus(String qualityStatus) { this.qualityStatus = qualityStatus; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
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
    public boolean isLowStock() {
        return currentQuantity != null && minimumQuantity != null && 
               currentQuantity.compareTo(minimumQuantity) <= 0;
    }
    
    public boolean isOutOfStock() {
        return currentQuantity == null || currentQuantity.compareTo(BigDecimal.ZERO) <= 0;
    }
    
    public boolean needsReorder() {
        return currentQuantity != null && reorderPoint != null && 
               currentQuantity.compareTo(reorderPoint) <= 0;
    }
    
    public String getStockStatus() {
        if (isOutOfStock()) return "OUT_OF_STOCK";
        if (isLowStock()) return "LOW_STOCK";
        if (needsReorder()) return "REORDER";
        return "NORMAL";
    }
    
    public String getDisplayName() {
        return itemName != null ? itemName : itemCode;
    }
    
    @Override
    public String toString() {
        return "Item{itemId=" + itemId + ", itemCode='" + itemCode + "', itemName='" + itemName + "'}";
    }
}
