package com.mediflow.model;

import java.math.BigDecimal;
import java.util.Date;

public class Position {
    private Long positionId;
    private String positionName;
    private Integer positionLevel;
    private BigDecimal baseSalaryMin;
    private BigDecimal baseSalaryMax;
    private Integer authorityLevel;
    private String description;
    private String isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 생성자
    public Position() {}
    
    public Position(String positionName, Integer positionLevel, BigDecimal baseSalaryMin, BigDecimal baseSalaryMax, Integer authorityLevel) {
        this.positionName = positionName;
        this.positionLevel = positionLevel;
        this.baseSalaryMin = baseSalaryMin;
        this.baseSalaryMax = baseSalaryMax;
        this.authorityLevel = authorityLevel;
        this.isActive = "Y";
        this.createdDate = new Date();
        this.updatedDate = new Date();
        this.createdBy = "SYSTEM";
    }
    
    // Getter/Setter 메서드들
    public Long getPositionId() { return positionId; }
    public void setPositionId(Long positionId) { this.positionId = positionId; }
    
    public String getPositionName() { return positionName; }
    public void setPositionName(String positionName) { this.positionName = positionName; }
    
    public Integer getPositionLevel() { return positionLevel; }
    public void setPositionLevel(Integer positionLevel) { this.positionLevel = positionLevel; }
    
    public BigDecimal getBaseSalaryMin() { return baseSalaryMin; }
    public void setBaseSalaryMin(BigDecimal baseSalaryMin) { this.baseSalaryMin = baseSalaryMin; }
    
    public BigDecimal getBaseSalaryMax() { return baseSalaryMax; }
    public void setBaseSalaryMax(BigDecimal baseSalaryMax) { this.baseSalaryMax = baseSalaryMax; }
    
    public Integer getAuthorityLevel() { return authorityLevel; }
    public void setAuthorityLevel(Integer authorityLevel) { this.authorityLevel = authorityLevel; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }
    
    // setActive 메서드 추가 (boolean 타입 지원)
    public void setActive(boolean active) { 
        this.isActive = active ? "Y" : "N"; 
    }
    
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
    
    public boolean isSenior() {
        return positionLevel != null && positionLevel >= 5;
    }
    
    public boolean isManager() {
        return positionLevel != null && positionLevel >= 4;
    }
    
    public boolean isEntryLevel() {
        return positionLevel != null && positionLevel <= 2;
    }
    
    @Override
    public String toString() {
        return "Position{positionId=" + positionId + ", positionName='" + positionName + "', level=" + positionLevel + "}";
    }
}
