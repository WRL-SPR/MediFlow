package com.mediflow.model;

import java.util.Date;

public class UserLoginHistory {
    private Long historyId;
    private Long userId;
    private String username;
    private Date loginTime;
    private Date logoutTime;
    private String ipAddress;
    private String userAgent;
    private String loginStatus;
    
    // 생성자
    public UserLoginHistory() {}
    
    public UserLoginHistory(Long userId, String username, String ipAddress, String userAgent) {
        this.userId = userId;
        this.username = username;
        this.ipAddress = ipAddress;
        this.userAgent = userAgent;
        this.loginTime = new Date();
        this.loginStatus = "SUCCESS";
    }
    
    // Getter/Setter 메서드들
    public Long getHistoryId() { return historyId; }
    public void setHistoryId(Long historyId) { this.historyId = historyId; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public Date getLoginTime() { return loginTime; }
    public void setLoginTime(Date loginTime) { this.loginTime = loginTime; }
    
    public Date getLogoutTime() { return logoutTime; }
    public void setLogoutTime(Date logoutTime) { this.logoutTime = logoutTime; }
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }
    
    public String getLoginStatus() { return loginStatus; }
    public void setLoginStatus(String loginStatus) { this.loginStatus = loginStatus; }
    
    // 유틸리티 메서드
    public void setLogout() {
        this.logoutTime = new Date();
    }
    
    public boolean isSuccess() {
        return "SUCCESS".equals(loginStatus);
    }
    
    public long getSessionDuration() {
        if (loginTime != null && logoutTime != null) {
            return logoutTime.getTime() - loginTime.getTime();
        }
        return 0;
    }
    
    @Override
    public String toString() {
        return "UserLoginHistory{historyId=" + historyId + ", username='" + username + "', status='" + loginStatus + "'}";
    }
} 