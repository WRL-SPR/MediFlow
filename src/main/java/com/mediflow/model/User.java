package com.mediflow.model;

import java.util.Date;

public class User {
    private Long userId;
    private String username;
    private String password;
    private String role;
    private Long employeeId;
    private String isActive;
    private Date lastLoginDate;
    private Integer loginAttempts;
    private Date lockedUntil;
    private Date passwordChangedDate;
    private String mustChangePassword;
    private String twoFactorEnabled;
    private Integer sessionTimeout;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // Employee 정보 (JOIN용)
    private Employee employee;
    
    // 생성자
    public User() {}
    
    public User(String username, String password, String role) {
        this.username = username;
        this.password = password;
        this.role = role;
        this.isActive = "Y";
        this.loginAttempts = 0;
        this.mustChangePassword = "N";
        this.twoFactorEnabled = "N";
        this.sessionTimeout = 3600;
        this.createdDate = new Date();
        this.updatedDate = new Date();
        this.createdBy = "SYSTEM";
    }
    
    // Getter/Setter 메서드들
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    
    public Long getEmployeeId() { return employeeId; }
    public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }
    
    public Date getLastLoginDate() { return lastLoginDate; }
    public void setLastLoginDate(Date lastLoginDate) { this.lastLoginDate = lastLoginDate; }
    
    public Integer getLoginAttempts() { return loginAttempts; }
    public void setLoginAttempts(Integer loginAttempts) { this.loginAttempts = loginAttempts; }
    
    public Date getLockedUntil() { return lockedUntil; }
    public void setLockedUntil(Date lockedUntil) { this.lockedUntil = lockedUntil; }
    
    public Date getPasswordChangedDate() { return passwordChangedDate; }
    public void setPasswordChangedDate(Date passwordChangedDate) { this.passwordChangedDate = passwordChangedDate; }
    
    public String getMustChangePassword() { return mustChangePassword; }
    public void setMustChangePassword(String mustChangePassword) { this.mustChangePassword = mustChangePassword; }
    
    public String getTwoFactorEnabled() { return twoFactorEnabled; }
    public void setTwoFactorEnabled(String twoFactorEnabled) { this.twoFactorEnabled = twoFactorEnabled; }
    
    public Integer getSessionTimeout() { return sessionTimeout; }
    public void setSessionTimeout(Integer sessionTimeout) { this.sessionTimeout = sessionTimeout; }
    
    public Date getCreatedDate() { return createdDate; }
    public void setCreatedDate(Date createdDate) { this.createdDate = createdDate; }
    
    public Date getUpdatedDate() { return updatedDate; }
    public void setUpdatedDate(Date updatedDate) { this.updatedDate = updatedDate; }
    
    public String getCreatedBy() { return createdBy; }
    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }
    
    public String getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(String updatedBy) { this.updatedBy = updatedBy; }
    
    public Employee getEmployee() { return employee; }
    public void setEmployee(Employee employee) { this.employee = employee; }
    
    // 유틸리티 메서드
    public boolean isLocked() {
        return lockedUntil != null && lockedUntil.after(new Date());
    }
    
    public boolean isPasswordExpired() {
        return "Y".equals(mustChangePassword);
    }
    
    public boolean isTwoFactorEnabled() {
        return "Y".equals(twoFactorEnabled);
    }
    
    // 기존 코드 호환성을 위한 메서드들 추가
    public String getName() {
        return employee != null ? employee.getName() : null;
    }
    
    public void setName(String name) {
        if (employee == null) {
            employee = new Employee();
        }
        employee.setName(name);
    }
    
    public String getBirth() {
        return employee != null && employee.getBirthDate() != null ? 
            employee.getBirthDate().toString() : null;
    }
    
    public void setBirth(String birth) {
        // 기존 코드 호환성만을 위한 메서드
    }
    
    public String getEmail() {
        return employee != null ? employee.getEmail() : null;
    }
    
    public void setEmail(String email) {
        if (employee == null) {
            employee = new Employee();
        }
        employee.setEmail(email);
    }
    
    public String getPhone() {
        return employee != null ? employee.getPhone() : null;
    }
    
    public void setPhone(String phone) {
        if (employee == null) {
            employee = new Employee();
        }
        employee.setPhone(phone);
    }
    
    public String getDepartment() {
        // 기존 코드 호환성을 위한 메서드
        return null;
    }
    
    public void setDepartment(String department) {
        // 기존 코드 호환성만을 위한 메서드
    }
    
    public String getPosition() {
        // 기존 코드 호환성을 위한 메서드
        return null;
    }
    
    public void setPosition(String position) {
        // 기존 코드 호환성만을 위한 메서드
    }
    
    public boolean isActive() {
        return "Y".equals(isActive);
    }
    
    public void setActive(boolean active) {
        this.isActive = active ? "Y" : "N";
    }
    
    public Date getLastLogin() {
        return lastLoginDate;
    }
    
    public void setLastLogin(Date lastLogin) {
        this.lastLoginDate = lastLogin;
    }
    
    public String getDisplayName() {
        String name = getName();
        return name != null && !name.isEmpty() ? name : username;
    }
    
    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }
    
    public boolean isUser() {
        return "USER".equals(role);
    }
    
    @Override
    public String toString() {
        return "User{userId=" + userId + ", username='" + username + "', role='" + role + "'}";
    }
}
