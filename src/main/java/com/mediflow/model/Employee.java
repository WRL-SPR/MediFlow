package com.mediflow.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 직원 정보를 담는 모델 클래스
 */
public class Employee {
    private Long employeeId;
    private String empNo;
    private String name;
    private String email;
    private String phone;
    private Date birthDate;
    private Date hireDate;
    private Date terminationDate;
    private Long departmentId; // Department 객체 대신 ID만 저장
    private Long positionId;   // Position 객체 대신 ID만 저장
    private BigDecimal baseSalary;
    private String employmentType;
    private String status;
    private String address;
    private String emergencyContact;
    private String isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 조인된 정보 (JSP에서 사용)
    private String departmentName;
    private String departmentCode;
    private String positionName;
    private Integer positionLevel;
    
    // 기본 생성자
    public Employee() {}
    
    // 전체 매개변수 생성자
    public Employee(Long employeeId, String empNo, String name, String email, String phone,
                   Date birthDate, Date hireDate, Date terminationDate, Long departmentId,
                   Long positionId, BigDecimal baseSalary, String employmentType, String status,
                   String address, String emergencyContact, String isActive, Date createdDate,
                   Date updatedDate, String createdBy, String updatedBy) {
        this.employeeId = employeeId;
        this.empNo = empNo;
        this.name = name;
        this.email = email;
        this.phone = phone;
        this.birthDate = birthDate;
        this.hireDate = hireDate;
        this.terminationDate = terminationDate;
        this.departmentId = departmentId;
        this.positionId = positionId;
        this.baseSalary = baseSalary;
        this.employmentType = employmentType;
        this.status = status;
        this.address = address;
        this.emergencyContact = emergencyContact;
        this.isActive = isActive;
        this.createdDate = createdDate;
        this.updatedDate = updatedDate;
        this.createdBy = createdBy;
        this.updatedBy = updatedBy;
    }
    
    // Getters and Setters
    public Long getEmployeeId() { return employeeId; }
    public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
    
    public String getEmpNo() { return empNo; }
    public void setEmpNo(String empNo) { this.empNo = empNo; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public Date getBirthDate() { return birthDate; }
    public void setBirthDate(Date birthDate) { this.birthDate = birthDate; }
    
    public Date getHireDate() { return hireDate; }
    public void setHireDate(Date hireDate) { this.hireDate = hireDate; }
    
    public Date getTerminationDate() { return terminationDate; }
    public void setTerminationDate(Date terminationDate) { this.terminationDate = terminationDate; }
    
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    
    public Long getPositionId() { return positionId; }
    public void setPositionId(Long positionId) { this.positionId = positionId; }
    
    public BigDecimal getBaseSalary() { return baseSalary; }
    public void setBaseSalary(BigDecimal baseSalary) { this.baseSalary = baseSalary; }
    
    public String getEmploymentType() { return employmentType; }
    public void setEmploymentType(String employmentType) { this.employmentType = employmentType; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    
    public String getEmergencyContact() { return emergencyContact; }
    public void setEmergencyContact(String emergencyContact) { this.emergencyContact = emergencyContact; }
    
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
    
    // 조인된 정보 getter/setter
    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }
    
    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }
    
    public String getPositionName() { return positionName; }
    public void setPositionName(String positionName) { this.positionName = positionName; }
    
    public Integer getPositionLevel() { return positionLevel; }
    public void setPositionLevel(Integer positionLevel) { this.positionLevel = positionLevel; }
    
    // 유틸리티 메서드
    public boolean isActive() {
        return "Y".equals(isActive);
    }
    
    public boolean isTerminated() {
        return terminationDate != null;
    }
    
    public String getDisplayName() {
        return empNo + " - " + name;
    }
    
    
    @Override
    public String toString() {
        return "Employee{" +
                "employeeId=" + employeeId +
                ", empNo='" + empNo + '\'' +
                ", name='" + name + '\'' +
                ", email='" + email + '\'' +
                ", departmentId=" + departmentId +
                ", positionId=" + positionId +
                ", isActive='" + isActive + '\'' +
                '}';
    }
}
