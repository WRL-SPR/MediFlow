package com.mediflow.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 주문 항목 정보를 담는 모델 클래스
 */
public class OrderItem {
    private Long orderItemId;
    private Long orderId;
    private Integer lineNumber;
    private String itemCode;
    private String itemName;
    private String itemCategory;
    private String itemDescription;
    private String manufacturer;
    private String modelNumber;
    private String batchLotNumber;
    private Date expiryDate;
    private String unitOfMeasure;
    private BigDecimal orderedQuantity;
    private BigDecimal receivedQuantity;
    private BigDecimal unitPrice;
    private BigDecimal discountPercent;
    private BigDecimal discountAmount;
    private BigDecimal taxPercent;
    private BigDecimal taxAmount;
    private BigDecimal lineTotal;
    private String itemStatus;
    private String qualityStatus;
    private String storageLocation;
    private String storageConditions;
    private String handlingInstructions;
    private String regulatoryInfo;
    private String isControlledSubstance;
    private String requiresPrescription;
    private String isHazardous;
    private Integer shelfLifeDays;
    private BigDecimal minimumStockLevel;
    private BigDecimal maximumStockLevel;
    private BigDecimal reorderPoint;
    private String itemNotes;
    private String quantity;  // 수량 (문자열로 저장, 다양한 단위 지원)
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 기본 생성자
    public OrderItem() {}
    
    // 전체 매개변수 생성자
    public OrderItem(Long orderItemId, Long orderId, Integer lineNumber, String itemCode, String itemName,
                    String itemCategory, String itemDescription, String manufacturer, String modelNumber,
                    String batchLotNumber, Date expiryDate, String unitOfMeasure, BigDecimal orderedQuantity,
                    BigDecimal receivedQuantity, BigDecimal unitPrice, BigDecimal discountPercent,
                    BigDecimal discountAmount, BigDecimal taxPercent, BigDecimal taxAmount, BigDecimal lineTotal,
                    String itemStatus, String qualityStatus, String storageLocation, String storageConditions,
                    String handlingInstructions, String regulatoryInfo, String isControlledSubstance,
                    String requiresPrescription, String isHazardous, Integer shelfLifeDays,
                    BigDecimal minimumStockLevel, BigDecimal maximumStockLevel, BigDecimal reorderPoint,
                    String itemNotes, Date createdDate, Date updatedDate, String createdBy, String updatedBy) {
        this.orderItemId = orderItemId;
        this.orderId = orderId;
        this.lineNumber = lineNumber;
        this.itemCode = itemCode;
        this.itemName = itemName;
        this.itemCategory = itemCategory;
        this.itemDescription = itemDescription;
        this.manufacturer = manufacturer;
        this.modelNumber = modelNumber;
        this.batchLotNumber = batchLotNumber;
        this.expiryDate = expiryDate;
        this.unitOfMeasure = unitOfMeasure;
        this.orderedQuantity = orderedQuantity;
        this.receivedQuantity = receivedQuantity;
        this.unitPrice = unitPrice;
        this.discountPercent = discountPercent;
        this.discountAmount = discountAmount;
        this.taxPercent = taxPercent;
        this.taxAmount = taxAmount;
        this.lineTotal = lineTotal;
        this.itemStatus = itemStatus;
        this.qualityStatus = qualityStatus;
        this.storageLocation = storageLocation;
        this.storageConditions = storageConditions;
        this.handlingInstructions = handlingInstructions;
        this.regulatoryInfo = regulatoryInfo;
        this.isControlledSubstance = isControlledSubstance;
        this.requiresPrescription = requiresPrescription;
        this.isHazardous = isHazardous;
        this.shelfLifeDays = shelfLifeDays;
        this.minimumStockLevel = minimumStockLevel;
        this.maximumStockLevel = maximumStockLevel;
        this.reorderPoint = reorderPoint;
        this.itemNotes = itemNotes;
        this.createdDate = createdDate;
        this.updatedDate = updatedDate;
        this.createdBy = createdBy;
        this.updatedBy = updatedBy;
    }
    
    // Getters and Setters
    public Long getOrderItemId() { return orderItemId; }
    public void setOrderItemId(Long orderItemId) { this.orderItemId = orderItemId; }
    
    public Long getItemId() { return orderItemId; } // getItemId()는 getOrderItemId()와 동일
    
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    
    public Integer getLineNumber() { return lineNumber; }
    public void setLineNumber(Integer lineNumber) { this.lineNumber = lineNumber; }
    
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
    
    public Date getExpiryDate() { return expiryDate; }
    public void setExpiryDate(Date expiryDate) { this.expiryDate = expiryDate; }
    
    public String getUnitOfMeasure() { return unitOfMeasure; }
    public void setUnitOfMeasure(String unitOfMeasure) { this.unitOfMeasure = unitOfMeasure; }
    
    public BigDecimal getOrderedQuantity() { return orderedQuantity; }
    public void setOrderedQuantity(BigDecimal orderedQuantity) { this.orderedQuantity = orderedQuantity; }
    
    public BigDecimal getReceivedQuantity() { return receivedQuantity; }
    public void setReceivedQuantity(BigDecimal receivedQuantity) { this.receivedQuantity = receivedQuantity; }
    
    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
    
    public BigDecimal getDiscountPercent() { return discountPercent; }
    public void setDiscountPercent(BigDecimal discountPercent) { this.discountPercent = discountPercent; }
    
    public BigDecimal getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(BigDecimal discountAmount) { this.discountAmount = discountAmount; }
    
    public BigDecimal getTaxPercent() { return taxPercent; }
    public void setTaxPercent(BigDecimal taxPercent) { this.taxPercent = taxPercent; }
    
    public BigDecimal getTaxAmount() { return taxAmount; }
    public void setTaxAmount(BigDecimal taxAmount) { this.taxAmount = taxAmount; }
    
    public BigDecimal getLineTotal() { return lineTotal; }
    public void setLineTotal(BigDecimal lineTotal) { this.lineTotal = lineTotal; }
    
    public String getItemStatus() { return itemStatus; }
    public void setItemStatus(String itemStatus) { this.itemStatus = itemStatus; }
    
    public String getQualityStatus() { return qualityStatus; }
    public void setQualityStatus(String qualityStatus) { this.qualityStatus = qualityStatus; }
    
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
    
    public BigDecimal getMinimumStockLevel() { return minimumStockLevel; }
    public void setMinimumStockLevel(BigDecimal minimumStockLevel) { this.minimumStockLevel = minimumStockLevel; }
    
    public BigDecimal getMaximumStockLevel() { return maximumStockLevel; }
    public void setMaximumStockLevel(BigDecimal maximumStockLevel) { this.maximumStockLevel = maximumStockLevel; }
    
    public BigDecimal getReorderPoint() { return reorderPoint; }
    public void setReorderPoint(BigDecimal reorderPoint) { this.reorderPoint = reorderPoint; }
    
    public String getItemNotes() { return itemNotes; }
    public void setItemNotes(String itemNotes) { this.itemNotes = itemNotes; }
    
    public String getQuantity() { return quantity; }
    public void setQuantity(String quantity) { this.quantity = quantity; }
    
    public Date getCreatedDate() { return createdDate; }
    public void setCreatedDate(Date createdDate) { this.createdDate = createdDate; }
    
    public Date getUpdatedDate() { return updatedDate; }
    public void setUpdatedDate(Date updatedDate) { this.updatedDate = updatedDate; }
    
    public String getCreatedBy() { return createdBy; }
    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }
    
    public String getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(String updatedBy) { this.updatedBy = updatedBy; }
    
    // 유틸리티 메서드
    public boolean isControlledSubstance() {
        return "Y".equals(isControlledSubstance);
    }
    
    public boolean requiresPrescription() {
        return "Y".equals(requiresPrescription);
    }
    
    public boolean isHazardous() {
        return "Y".equals(isHazardous);
    }
    
    public boolean isExpired() {
        if (expiryDate == null) return false;
        return new Date().after(expiryDate);
    }
    
    public boolean isExpiringSoon(int days) {
        if (expiryDate == null) return false;
        long diffInMillies = expiryDate.getTime() - new Date().getTime();
        long diffInDays = diffInMillies / (1000L * 60 * 60 * 24);
        return diffInDays <= days && diffInDays >= 0;
    }
    
    public BigDecimal getRemainingQuantity() {
        if (orderedQuantity == null || receivedQuantity == null) return BigDecimal.ZERO;
        return orderedQuantity.subtract(receivedQuantity);
    }
    
    public boolean isFullyReceived() {
        return getRemainingQuantity().compareTo(BigDecimal.ZERO) <= 0;
    }
    
    @Override
    public String toString() {
        return "OrderItem{" +
                "orderItemId=" + orderItemId +
                ", orderId=" + orderId +
                ", lineNumber=" + lineNumber +
                ", itemCode='" + itemCode + '\'' +
                ", itemName='" + itemName + '\'' +
                ", orderedQuantity=" + orderedQuantity +
                ", unitPrice=" + unitPrice +
                ", lineTotal=" + lineTotal +
                '}';
    }
}

