package com.mediflow.dao;

import com.mediflow.model.DataAuditLog;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class DataAuditLogDAO extends BaseDAO {
    
    // 감사 로그 저장
    public boolean saveAuditLog(DataAuditLog auditLog) {
        String sql = "INSERT INTO data_audit_log (table_name, operation_type, record_id, old_values, new_values, changed_by, session_id) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, auditLog.getTableName());
            pstmt.setString(2, auditLog.getOperationType());
            pstmt.setObject(3, auditLog.getRecordId());
            pstmt.setString(4, auditLog.getOldValues());
            pstmt.setString(5, auditLog.getNewValues());
            pstmt.setString(6, auditLog.getChangedBy());
            pstmt.setString(7, auditLog.getSessionId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // 테이블별 감사 로그 조회
    public List<DataAuditLog> getAuditLogByTable(String tableName, int limit) {
        String sql = "SELECT * FROM data_audit_log WHERE table_name = ? ORDER BY change_date DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        List<DataAuditLog> auditLogs = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, tableName);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                auditLogs.add(mapResultSetToAuditLog(rs));
            }
        } catch (SQLException e) {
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
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, changedBy);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                auditLogs.add(mapResultSetToAuditLog(rs));
            }
        } catch (SQLException e) {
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
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setTimestamp(1, new Timestamp(fromDate.getTime()));
            pstmt.setTimestamp(2, new Timestamp(toDate.getTime()));
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                auditLogs.add(mapResultSetToAuditLog(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return auditLogs;
    }
    
    // ResultSet을 DataAuditLog 객체로 매핑
    private DataAuditLog mapResultSetToAuditLog(ResultSet rs) throws SQLException {
        DataAuditLog auditLog = new DataAuditLog();
        auditLog.setAuditId(rs.getLong("audit_id"));
        auditLog.setTableName(rs.getString("table_name"));
        auditLog.setOperationType(rs.getString("operation_type"));
        auditLog.setRecordId(rs.getLong("record_id"));
        auditLog.setOldValues(rs.getString("old_values"));
        auditLog.setNewValues(rs.getString("new_values"));
        auditLog.setChangedBy(rs.getString("changed_by"));
        auditLog.setChangeDate(rs.getTimestamp("change_date"));
        auditLog.setSessionId(rs.getString("session_id"));
        return auditLog;
    }
} 