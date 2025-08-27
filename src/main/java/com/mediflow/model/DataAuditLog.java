package com.mediflow.model;

import java.util.Date;

public class DataAuditLog {
    private Long auditId;
    private String tableName;
    private String operationType;
    private Long recordId;
    private String oldValues;
    private String newValues;
    private String changedBy;
    private Date changeDate;
    private String sessionId;
    
    // 생성자
    public DataAuditLog() {}
    
    public DataAuditLog(String tableName, String operationType, Long recordId, String changedBy) {
        this.tableName = tableName;
        this.operationType = operationType;
        this.recordId = recordId;
        this.changedBy = changedBy;
        this.changeDate = new Date();
    }
    
    // Getter/Setter 메서드들
    public Long getAuditId() { return auditId; }
    public void setAuditId(Long auditId) { this.auditId = auditId; }
    
    public String getTableName() { return tableName; }
    public void setTableName(String tableName) { this.tableName = tableName; }
    
    public String getOperationType() { return operationType; }
    public void setOperationType(String operationType) { this.operationType = operationType; }
    
    public Long getRecordId() { return recordId; }
    public void setRecordId(Long recordId) { this.recordId = recordId; }
    
    public String getOldValues() { return oldValues; }
    public void setOldValues(String oldValues) { this.oldValues = oldValues; }
    
    public String getNewValues() { return newValues; }
    public void setNewValues(String newValues) { this.newValues = newValues; }
    
    public String getChangedBy() { return changedBy; }
    public void setChangedBy(String changedBy) { this.changedBy = changedBy; }
    
    public Date getChangeDate() { return changeDate; }
    public void setChangeDate(Date changeDate) { this.changeDate = changeDate; }
    
    public String getSessionId() { return sessionId; }
    public void setSessionId(String sessionId) { this.sessionId = sessionId; }
    
    // 유틸리티 메서드
    public boolean isInsert() {
        return "INSERT".equals(operationType);
    }
    
    public boolean isUpdate() {
        return "UPDATE".equals(operationType);
    }
    
    public boolean isDelete() {
        return "DELETE".equals(operationType);
    }
    
    @Override
    public String toString() {
        return "DataAuditLog{auditId=" + auditId + ", table='" + tableName + "', operation='" + operationType + "'}";
    }
} 