package com.mediflow.dao;

import com.mediflow.model.UserLoginHistory;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class UserLoginHistoryDAO extends BaseDAO {
    
    // 로그인 이력 저장
    public boolean saveLoginHistory(UserLoginHistory history) {
        String sql = "INSERT INTO user_login_history (user_id, username, login_time, ip_address, user_agent, login_status) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, history.getUserId());
            pstmt.setString(2, history.getUsername());
            pstmt.setTimestamp(3, new Timestamp(history.getLoginTime().getTime()));
            pstmt.setString(4, history.getIpAddress());
            pstmt.setString(5, history.getUserAgent());
            pstmt.setString(6, history.getLoginStatus());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // 로그아웃 시간 업데이트
    public boolean updateLogoutTime(Long historyId) {
        String sql = "UPDATE user_login_history SET logout_time = ? WHERE history_id = ?";
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setTimestamp(1, new Timestamp(System.currentTimeMillis()));
            pstmt.setLong(2, historyId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // 사용자별 로그인 이력 조회
    public List<UserLoginHistory> getLoginHistoryByUserId(Long userId, int limit) {
        String sql = "SELECT * FROM user_login_history WHERE user_id = ? ORDER BY login_time DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        List<UserLoginHistory> historyList = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                historyList.add(mapResultSetToLoginHistory(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return historyList;
    }
    
    // 최근 로그인 이력 조회 (전체)
    public List<UserLoginHistory> getRecentLoginHistory(int limit) {
        String sql = "SELECT * FROM user_login_history ORDER BY login_time DESC";
        if (limit > 0) {
            sql += " FETCH FIRST " + limit + " ROWS ONLY";
        }
        
        List<UserLoginHistory> historyList = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                historyList.add(mapResultSetToLoginHistory(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return historyList;
    }
    
    // 실패한 로그인 시도 조회
    public List<UserLoginHistory> getFailedLoginAttempts(Date fromDate, Date toDate) {
        String sql = "SELECT * FROM user_login_history WHERE login_status = 'FAILED' AND login_time BETWEEN ? AND ? ORDER BY login_time DESC";
        
        List<UserLoginHistory> historyList = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setTimestamp(1, new Timestamp(fromDate.getTime()));
            pstmt.setTimestamp(2, new Timestamp(toDate.getTime()));
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                historyList.add(mapResultSetToLoginHistory(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return historyList;
    }
    
    private Connection getConnection() {
		// TODO Auto-generated method stub
		return null;
	}

	// ResultSet을 UserLoginHistory 객체로 매핑
    private UserLoginHistory mapResultSetToLoginHistory(ResultSet rs) throws SQLException {
        UserLoginHistory history = new UserLoginHistory();
        history.setHistoryId(rs.getLong("history_id"));
        history.setUserId(rs.getLong("user_id"));
        history.setUsername(rs.getString("username"));
        history.setLoginTime(rs.getTimestamp("login_time"));
        history.setLogoutTime(rs.getTimestamp("logout_time"));
        history.setIpAddress(rs.getString("ip_address"));
        history.setUserAgent(rs.getString("user_agent"));
        history.setLoginStatus(rs.getString("login_status"));
        return history;
    }
} 