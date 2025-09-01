package com.mediflow.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * 부서 정보를 담는 모델 클래스
 */
public class Department {
    private Long departmentId;
    private String deptCode;
    private String deptName;
    private String deptType;
    private BigDecimal budget;
    private Long managerId; // Employee 객체 대신 ID만 저장
    private Long parentDeptId;
    private String description;
    private String isActive;
    private Timestamp createdDate;
    private Timestamp updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 기본 생성자
    public Department() {}
    
    // 전체 매개변수 생성자
    public Department(Long departmentId, String deptCode, String deptName, String deptType, 
                     BigDecimal budget, Long managerId, Long parentDeptId, String description, 
                     String isActive, Timestamp createdDate, Timestamp updatedDate, 
                     String createdBy, String updatedBy) {
        this.departmentId = departmentId;
        this.deptCode = deptCode;
        this.deptName = deptName;
        this.deptType = deptType;
        this.budget = budget;
        this.managerId = managerId;
        this.parentDeptId = parentDeptId;
        this.description = description;
        this.isActive = isActive;
        this.createdDate = createdDate;
        this.updatedDate = updatedDate;
        this.createdBy = createdBy;
        this.updatedBy = updatedBy;
    }
    
    // Getters and Setters
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    
    public String getDeptCode() { return deptCode; }
    public void setDeptCode(String deptCode) { this.deptCode = deptCode; }
    
    public String getDeptName() { return deptName; }
    public void setDeptName(String deptName) { this.deptName = deptName; }
    
    public String getDeptType() { return deptType; }
    public void setDeptType(String deptType) { this.deptType = deptType; }
    
    public BigDecimal getBudget() { return budget; }
    public void setBudget(BigDecimal budget) { this.budget = budget; }
    
    public Long getManagerId() { return managerId; }
    public void setManagerId(Long managerId) { this.managerId = managerId; }
    
    public Long getParentDeptId() { return parentDeptId; }
    public void setParentDeptId(Long parentDeptId) { this.parentDeptId = parentDeptId; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }
    
    // setActive 메서드 추가 (boolean 타입 지원)
    public void setActive(boolean active) { 
        this.isActive = active ? "Y" : "N"; 
    }
    
    public Timestamp getCreatedDate() { return createdDate; }
    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }
    
    public Timestamp getUpdatedDate() { return updatedDate; }
    public void setUpdatedDate(Timestamp updatedDate) { this.updatedDate = updatedDate; }
    
    public String getCreatedBy() { return createdBy; }
    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }
    
    public String getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(String updatedBy) { this.updatedBy = updatedBy; }
    
    // 유틸리티 메서드
    public boolean isActive() {
        return "Y".equals(isActive);
    }
    
    public String getDisplayName() {
        return deptCode + " - " + deptName;
    }
    
    @Override
    public String toString() {
        return "Department{" +
                "departmentId=" + departmentId +
                ", deptCode='" + deptCode + '\'' +
                ", deptName='" + deptName + '\'' +
                ", deptType='" + deptType + '\'' +
                ", budget=" + budget +
                ", managerId=" + managerId +
                ", parentDeptId=" + parentDeptId +
                ", isActive='" + isActive + '\'' +
                '}';
    }
}
