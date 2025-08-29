package com.mediflow.dao;

import com.mediflow.model.DataAuditLog;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

public class DataAuditLogDAO extends BaseDAO {
    
    // 감사 로그 저장
    public boolean saveAuditLog(DataAuditLog auditLog) {
        String sql = "INSERT INTO data_audit_log (table_name, operation_type, record_id, old_values, new_values, changed_by, session_id) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try {
            int result = executeUpdate(sql, 
                auditLog.getTableName(),
                auditLog.getOperationType(),
                auditLog.getRecordId(),
                auditLog.getOldValues(),
                auditLog.getNewValues(),
                auditLog.getChangedBy(),
                auditLog.getSessionId()
            );
            
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    


	// 테이블별 감사 로그 조회
    public List<DataAuditLog> getAuditLogByTable(String tableName, int limit) {
        String sql = "SELECT audit_id, table_name, operation_type, record_id, " +
                    "TO_CHAR(old_values) as old_values, " +
                    "TO_CHAR(new_values) as new_values, " +
                    "changed_by, change_date, session_id " +
                    "FROM data_audit_log WHERE table_name = ? ORDER BY change_date DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        System.out.println("[DataAuditLogDAO] 테이블별 로그 조회 시작: tableName=" + tableName + ", limit=" + limit);
        System.out.println("[DataAuditLogDAO] SQL: " + sql);
        
        List<DataAuditLog> auditLogs = new ArrayList<>();
        
        try {
            List<Map<String, Object>> results = selectList(sql, tableName);
            System.out.println("[DataAuditLogDAO] 조회된 결과 수: " + (results != null ? results.size() : "null"));
            
            for (Map<String, Object> row : results) {
                try {
                    DataAuditLog auditLog = mapRowToAuditLog(row);
                    auditLogs.add(auditLog);
                    System.out.println("[DataAuditLogDAO] 로그 매핑 성공: " + auditLog.getTableName() + " - " + auditLog.getOperationType());
                } catch (Exception e) {
                    System.err.println("[DataAuditLogDAO] 로그 매핑 실패: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            
            System.out.println("[DataAuditLogDAO] 최종 반환할 로그 수: " + auditLogs.size());
            
        } catch (Exception e) {
            System.err.println("[DataAuditLogDAO] 로그 조회 실패: " + e.getMessage());
            e.printStackTrace();
        }
        return auditLogs;
    }
    
    // 사용자별 감사 로그 조회
    public List<DataAuditLog> getAuditLogByUser(String changedBy, int limit) {
        String sql = "SELECT * FROM data_audit_log WHERE changed_by = ? ORDER BY change_date DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        List<DataAuditLog> auditLogs = new ArrayList<>();
        
        try {
            List<Map<String, Object>> results = selectList(sql, changedBy);
            
            for (Map<String, Object> row : results) {
                auditLogs.add(mapRowToAuditLog(row));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return auditLogs;
    }
    
    // 기간별 감사 로그 조회
    public List<DataAuditLog> getAuditLogByDateRange(Date fromDate, Date toDate, int limit) {
        String sql = "SELECT * FROM data_audit_log WHERE change_date BETWEEN ? AND ? ORDER BY change_date DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        List<DataAuditLog> auditLogs = new ArrayList<>();
        
        try {
            List<Map<String, Object>> results = selectList(sql, 
                new Timestamp(fromDate.getTime()), 
                new Timestamp(toDate.getTime())
            );
            
            for (Map<String, Object> row : results) {
                auditLogs.add(mapRowToAuditLog(row));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return auditLogs;
    }
    
    // Map을 DataAuditLog 객체로 매핑
    private DataAuditLog mapRowToAuditLog(Map<String, Object> row) {
        System.out.println("[DataAuditLogDAO] mapRowToAuditLog 시작");
        
        try {
            DataAuditLog auditLog = new DataAuditLog();
            
            // 기본 필드 설정
            auditLog.setAuditId(((Number) row.get("audit_id")).longValue());
            auditLog.setTableName((String) row.get("table_name"));
            auditLog.setOperationType((String) row.get("operation_type"));
            auditLog.setRecordId(((Number) row.get("record_id")).longValue());
            
            System.out.println("[DataAuditLogDAO] 기본 필드 설정 완료");
            
            // TO_CHAR로 변환된 문자열 처리
            System.out.println("[DataAuditLogDAO] old_values 처리 시작");
            Object oldValuesObj = row.get("old_values");
            String oldValues = (oldValuesObj != null) ? oldValuesObj.toString() : null;
            auditLog.setOldValues(oldValues);
            
            System.out.println("[DataAuditLogDAO] new_values 처리 시작");
            Object newValuesObj = row.get("new_values");
            String newValues = (newValuesObj != null) ? newValuesObj.toString() : null;
            auditLog.setNewValues(newValues);
            
            System.out.println("[DataAuditLogDAO] 문자열 처리 완료");
            
            // 나머지 필드 설정
            auditLog.setChangedBy((String) row.get("changed_by"));
            auditLog.setChangeDate((Timestamp) row.get("change_date"));
            auditLog.setSessionId((String) row.get("session_id"));
            
            System.out.println("[DataAuditLogDAO] mapRowToAuditLog 완료");
            return auditLog;
            
        } catch (Exception e) {
            System.err.println("[DataAuditLogDAO] mapRowToAuditLog 오류: " + e.getMessage());
            e.printStackTrace();
            throw e; // 오류를 다시 던져서 상위에서 처리하도록 함
        }
    }
    

} 