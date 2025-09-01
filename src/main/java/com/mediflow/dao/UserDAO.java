package com.mediflow.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.List;
import java.util.ArrayList;
import com.mediflow.model.User;
import com.mediflow.util.DBUtil;

/**
 * 사용자 데이터 액세스 객체
 * Oracle 데이터베이스와 연동하여 사용자 정보를 관리합니다.
 */
public class UserDAO {
    
    private static final SimpleDateFormat DATE_FORMAT = new SimpleDateFormat("yyyy-MM-dd");
    private static final String USER_SEQUENCE = "SEQ_USER_ID";
    
    /**
     * 사용자명으로 사용자 조회 (alias 메소드)
     */
    public User findByUsername(String username) {
        return getUserByUsername(username);
    }
    
    /**
     * 사용자명으로 사용자 상세 정보 조회 (로그인용 최적화)
     */
    public User getUserByUsername(String username) {
        if (isEmptyString(username)) {
            System.out.println("[UserDAO] getUserByUsername: username이 null 또는 빈 문자열");
            return null;
        }
        
        // 로그인 시 필요한 최소한의 정보만 조회 (성능 최적화)
        String sql = "SELECT u.user_id, u.username, u.password, u.role, u.is_active, " +
                     "e.name, e.email " +
                     "FROM users u " +
                     "LEFT JOIN employees e ON u.employee_id = e.employee_id " +
                     "WHERE u.username = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username.trim());
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                User user = buildUserFromResultSet(rs);
                System.out.println("[UserDAO] 사용자 조회 성공: " + username);
                return user;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 조회 실패: " + username + " - " + e.getMessage());
            e.printStackTrace();
        }
        
        System.out.println("[UserDAO] 사용자를 찾을 수 없음: " + username);
        return null;
    }

    /**
     * 로그인 후 추가 사용자 정보 조회 (필요시에만)
     */
    public User getFullUserInfo(int userId) {
        String sql = "SELECT u.user_id, u.username, u.password, u.role, u.employee_id, " +
                     "u.is_active, u.created_date, u.last_login_date, " +
                     "e.name, e.email, e.phone, e.hire_date as birth, " +
                     "d.dept_name as department, p.position_name as position " +
                     "FROM users u " +
                     "LEFT JOIN employees e ON u.employee_id = e.employee_id " +
                     "LEFT JOIN departments d ON e.department_id = d.department_id " +
                     "LEFT JOIN positions p ON e.position_id = p.position_id " +
                     "WHERE u.user_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return buildUserFromResultSet(rs);
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 전체 사용자 정보 조회 실패: " + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * 사용자명 중복 확인
     */
    public boolean existsByUsername(String username) {
        if (isEmptyString(username)) {
            return false;
        }
        
        String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username.trim());
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                boolean exists = rs.getInt(1) > 0;
                System.out.println("[UserDAO] 사용자명 중복 확인: " + username + " → " + 
                                 (exists ? "존재함" : "사용가능"));
                return exists;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자명 중복 확인 실패: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * 이메일 중복 확인
     */
    public boolean existsByEmail(String email) {
        if (isEmptyString(email)) {
            return false;
        }
        
        String sql = "SELECT COUNT(*) FROM employees WHERE email = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email.trim());
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                boolean exists = rs.getInt(1) > 0;
                System.out.println("[UserDAO] 이메일 중복 확인: " + email + " → " + 
                                 (exists ? "존재함" : "사용가능"));
                return exists;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 이메일 중복 확인 실패: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * 완전한 사용자 생성 (회원가입용)
     */
    public boolean createFullUser(String name, String birth, String email, String phone, 
                                 String department, String position, String username, String encodedPassword) {
        
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 트랜잭션 시작
            
            // 1. 부서 ID 조회
            int departmentId = getDepartmentIdByName(conn, department);
            if (departmentId == 0) {
                // 부서가 없으면 기본 부서(관리부) 사용
                departmentId = 1;
            }
            
            // 2. 직급 ID 조회
            int positionId = getPositionIdByName(conn, position);
            if (positionId == 0) {
                // 직급이 없으면 기본 직급(사원) 사용
                positionId = 2;
            }
            
            // 3. 직원 생성
            String empSql = "INSERT INTO employees (employee_id, emp_no, name, email, phone, hire_date, " +
                           "department_id, position_id, base_salary, employment_type, status) " +
                           "VALUES (seq_employee_id.NEXTVAL, ?, ?, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?, 'FULL_TIME', 'ACTIVE')";
            
            PreparedStatement empStmt = conn.prepareStatement(empSql, new String[]{"employee_id"});
            String empNo = generateEmployeeId(department);
            
            empStmt.setString(1, empNo);
            empStmt.setString(2, name);
            empStmt.setString(3, email);
            empStmt.setString(4, phone);
            empStmt.setString(5, birth);
            empStmt.setInt(6, departmentId);
            empStmt.setInt(7, positionId);
            empStmt.setBigDecimal(8, new java.math.BigDecimal("2500000")); // 기본 급여
            
            int empResult = empStmt.executeUpdate();
            if (empResult == 0) {
                conn.rollback();
                return false;
            }
            
            // 생성된 직원 ID 가져오기
            ResultSet rs = empStmt.getGeneratedKeys();
            int employeeId = 0;
            if (rs.next()) {
                employeeId = rs.getInt(1);
            }
            rs.close();
            empStmt.close();
            
            // 4. 사용자 계정 생성 (트리거 우회)
            // 방법 1: 힌트 사용
            String userSql = "INSERT /*+ BYPASS_UJVC */ INTO users (user_id, username, password, role, employee_id, is_active, created_date) " +
                            "VALUES (seq_user_id.NEXTVAL, ?, ?, 'STAFF', ?, 'Y', SYSTIMESTAMP)";
            
            // 방법 2: 트리거 비활성화 후 INSERT (필요시)
            // String disableTriggerSql = "ALTER TRIGGER USERS_BI DISABLE";
            // PreparedStatement disableStmt = conn.prepareStatement(disableTriggerSql);
            // disableStmt.executeUpdate();
            // disableStmt.close();
            
            PreparedStatement userStmt = conn.prepareStatement(userSql);
            userStmt.setString(1, username);
            userStmt.setString(2, encodedPassword);
            userStmt.setInt(3, employeeId);
            
            int userResult = userStmt.executeUpdate();
            userStmt.close();
            
            if (userResult > 0) {
                conn.commit();
                System.out.println("[UserDAO] 사용자 생성 성공: " + username + " (직원ID: " + employeeId + ")");
                return true;
            } else {
                conn.rollback();
                return false;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 생성 실패: " + username + " - " + e.getMessage());
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        
        return false;
    }
    
    /**
     * 관리자 사용자 생성 (역할을 ADMIN으로 설정)
     */
    public boolean createAdminUser(String name, String birth, String email, String phone, 
                                  String department, String position, String username, String encodedPassword) {
        
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 트랜잭션 시작
            
            // 1. 부서 ID 조회
            int departmentId = getDepartmentIdByName(conn, department);
            if (departmentId == 0) {
                // 부서가 없으면 기본 부서(관리부) 사용
                departmentId = 1;
            }
            
            // 2. 직급 ID 조회
            int positionId = getPositionIdByName(conn, position);
            if (positionId == 0) {
                // 직급이 없으면 기본 직급(사원) 사용
                positionId = 2;
            }
            
            // 3. 직원 생성
            String empSql = "INSERT INTO employees (employee_id, emp_no, name, email, phone, hire_date, " +
                           "department_id, position_id, base_salary, employment_type, status) " +
                           "VALUES (seq_employee_id.NEXTVAL, ?, ?, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?, 'FULL_TIME', 'ACTIVE')";
            
            PreparedStatement empStmt = conn.prepareStatement(empSql, new String[]{"employee_id"});
            String empNo = generateEmployeeId(department);
            
            empStmt.setString(1, empNo);
            empStmt.setString(2, name);
            empStmt.setString(3, email);
            empStmt.setString(4, phone);
            empStmt.setString(5, birth);
            empStmt.setInt(6, departmentId);
            empStmt.setInt(7, positionId);
            empStmt.setBigDecimal(8, new java.math.BigDecimal("3000000")); // 관리자 기본 급여
            
            int empResult = empStmt.executeUpdate();
            if (empResult == 0) {
                conn.rollback();
                return false;
            }
            
            // 생성된 직원 ID 가져오기
            ResultSet rs = empStmt.getGeneratedKeys();
            int employeeId = 0;
            if (rs.next()) {
                employeeId = rs.getInt(1);
            }
            rs.close();
            empStmt.close();
            
            // 4. 관리자 사용자 계정 생성 (역할을 ADMIN으로 설정)
            String userSql = "INSERT INTO users (user_id, username, password, role, employee_id, is_active, created_date) " +
                            "VALUES (seq_user_id.NEXTVAL, ?, ?, 'ADMIN', ?, 'Y', SYSTIMESTAMP)";
            
            PreparedStatement userStmt = conn.prepareStatement(userSql);
            userStmt.setString(1, username);
            userStmt.setString(2, encodedPassword);
            userStmt.setInt(3, employeeId);
            
            int userResult = userStmt.executeUpdate();
            userStmt.close();
            
            if (userResult > 0) {
                conn.commit();
                System.out.println("[UserDAO] 관리자 사용자 생성 성공: " + username + " (직원ID: " + employeeId + ")");
                return true;
            } else {
                conn.rollback();
                return false;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 관리자 사용자 생성 실패: " + username + " - " + e.getMessage());
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
        
        return false;
    }
    
    /**
     * User 객체로 사용자 생성 (기존 직원에 대한 사용자 계정 생성)
     */
    public boolean createUser(User user) {
        if (user == null) {
            System.err.println("[UserDAO] createUser: User 객체가 null");
            return false;
        }
        
        String sql = "INSERT INTO users (user_id, username, password, role, employee_id, is_active, created_date) " +
                     "VALUES (seq_user_id.NEXTVAL, ?, ?, ?, ?, ?, SYSTIMESTAMP)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getRole() != null ? user.getRole() : "STAFF");
            
            Long employeeId = user.getEmployeeId();
            if (employeeId != null) {
                pstmt.setInt(4, employeeId.intValue());
            } else {
                pstmt.setNull(4, java.sql.Types.INTEGER);
            }
            
            pstmt.setString(5, user.isActive() ? "Y" : "N");
            
            int result = pstmt.executeUpdate();
            
            if (result > 0) {
                System.out.println("[UserDAO] User 객체로 사용자 생성 성공: " + user.getUsername());
                return true;
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 생성 실패: " + user.getUsername() + " - " + e.getMessage());
            e.printStackTrace();
        }
        
        return false;
    }
    
    /**
     * 마지막 로그인 시간 업데이트 (Long userId)
     */
    public void updateLastLogin(Long userId) {
        if (userId == null) {
            System.out.println("[UserDAO] updateLastLogin: userId가 null");
            return;
        }
        updateLastLogin(userId.intValue());
    }
    
    /**
     * 마지막 로그인 시간 업데이트 (int userId)
     */
    public void updateLastLogin(int userId) {
        String sql = "UPDATE users SET last_login_date = SYSTIMESTAMP WHERE user_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            int updated = pstmt.executeUpdate();
            
            if (updated > 0) {
                System.out.println("[UserDAO] 마지막 로그인 시간 업데이트 성공: userId=" + userId);
            } else {
                System.out.println("[UserDAO] 로그인 시간 업데이트 실패: 사용자를 찾을 수 없음 userId=" + userId);
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 로그인 시간 업데이트 실패: " + e.getMessage());
        }
    }
    
    /**
     * 마지막 로그인 시간 업데이트 (String username)
     */
    public void updateLastLogin(String username) {
        if (isEmptyString(username)) {
            System.out.println("[UserDAO] updateLastLogin: username이 null 또는 빈 문자열");
            return;
        }
        
        String sql = "UPDATE users SET last_login_date = SYSTIMESTAMP WHERE username = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username.trim());
            int updated = pstmt.executeUpdate();
            
            if (updated > 0) {
                System.out.println("[UserDAO] 마지막 로그인 시간 업데이트 성공: " + username);
            } else {
                System.out.println("[UserDAO] 로그인 시간 업데이트 실패: 사용자를 찾을 수 없음 " + username);
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 로그인 시간 업데이트 실패: " + e.getMessage());
        }
    }
    
    /**
     * 사용자 활성 상태 변경
     */
    public boolean updateUserStatus(String username, boolean isActive) {
        if (isEmptyString(username)) {
            return false;
        }
        
        String sql = "UPDATE users SET is_active = ? WHERE username = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, isActive ? 1 : 0);
            pstmt.setString(2, username.trim());
            
            int result = pstmt.executeUpdate();
            boolean success = result > 0;
            
            System.out.println("[UserDAO] 사용자 상태 변경: " + username + " → " + 
                             (isActive ? "활성" : "비활성") + " (" + (success ? "성공" : "실패") + ")");
            return success;
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 상태 변경 실패: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 사용자 검색 (관리자용)
     */
    public List<User> searchUsers(String searchTerm, String department, String role) {
        List<User> users = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        
        sql.append("SELECT u.user_id, u.username, u.password, u.role, u.employee_id, ");
        sql.append("u.is_active, u.created_date, u.last_login_date, ");
        sql.append("e.name, e.email, e.phone, e.hire_date as birth, ");
        sql.append("d.dept_name as department, p.position_name as position ");
        sql.append("FROM users u ");
        sql.append("LEFT JOIN employees e ON u.employee_id = e.employee_id ");
        sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
        sql.append("LEFT JOIN positions p ON e.position_id = p.position_id ");
        sql.append("WHERE 1=1 ");
        
        List<String> params = new ArrayList<>();
        
        if (!isEmptyString(searchTerm)) {
            sql.append("AND (e.name LIKE ? OR u.username LIKE ? OR e.email LIKE ?) ");
            String searchPattern = "%" + searchTerm.trim() + "%";
            params.add(searchPattern);
            params.add(searchPattern);
            params.add(searchPattern);
        }
        
        if (!isEmptyString(department)) {
            sql.append("AND d.dept_name = ? ");
            params.add(department.trim());
        }
        
        if (!isEmptyString(role)) {
            sql.append("AND u.role = ? ");
            params.add(role.trim());
        }
        
        sql.append("ORDER BY u.created_date DESC");
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                pstmt.setString(i + 1, params.get(i));
            }
            
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                User user = buildUserFromResultSet(rs);
                users.add(user);
            }
            
            System.out.println("[UserDAO] 사용자 검색 완료: " + users.size() + "명 발견");
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 검색 실패: " + e.getMessage());
            e.printStackTrace();
        }
        
        return users;
    }
    
    /**
     * 전체 사용자 수 조회
     */
    public int getTotalUserCount() {
        return getUserCount("SELECT COUNT(*) FROM users");
    }
    
    /**
     * 활성 사용자 수 조회
     */
    public int getActiveUserCount() {
        return getUserCount("SELECT COUNT(*) FROM users WHERE is_active = 'Y'");
    }
    
    /**
     * 부서별 사용자 수 조회
     */
    public int getUserCountByDepartment(String department) {
        if (isEmptyString(department)) {
            return 0;
        }
        
        String sql = "SELECT COUNT(*) FROM users u " +
                     "LEFT JOIN employees e ON u.employee_id = e.employee_id " +
                     "LEFT JOIN departments d ON e.department_id = d.department_id " +
                     "WHERE d.dept_name = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, department.trim());
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 부서별 사용자 수 조회 실패: " + e.getMessage());
        }
        
        return 0;
    }
    
    // ==================== 유틸리티 메소드들 ====================
    
    /**
     * ResultSet에서 User 객체 생성 (안전한 컬럼 접근)
     */
    private User buildUserFromResultSet(ResultSet rs) throws SQLException {
        User user = new User();
        
        // 기본 사용자 정보 (항상 존재)
        user.setUserId(Long.valueOf(rs.getInt("USER_ID")));
        user.setUsername(rs.getString("USERNAME"));
        user.setPassword(rs.getString("PASSWORD"));
        user.setRole(rs.getString("ROLE"));
        
        // 선택적 정보 (존재하지 않을 수 있음)
        try {
            user.setActive("Y".equals(rs.getString("IS_ACTIVE")));
        } catch (SQLException e) {
            user.setActive(true); // 기본값
        }
        
        try {
            user.setName(rs.getString("NAME"));
        } catch (SQLException e) {
            user.setName(null);
        }
        
        try {
            user.setEmail(rs.getString("EMAIL"));
        } catch (SQLException e) {
            user.setEmail(null);
        }
        
        try {
            user.setPhone(rs.getString("PHONE"));
        } catch (SQLException e) {
            user.setPhone(null);
        }
        
        try {
            user.setDepartment(rs.getString("DEPARTMENT"));
        } catch (SQLException e) {
            user.setDepartment(null);
        }
        
        try {
            user.setPosition(rs.getString("POSITION"));
        } catch (SQLException e) {
            user.setPosition(null);
        }
        
        try {
            // birth 컬럼 (HIRE_DATE as BIRTH 별칭)
            Date birthDate = rs.getDate("BIRTH");
            user.setBirth(birthDate != null ? DATE_FORMAT.format(birthDate) : null);
        } catch (SQLException e) {
            user.setBirth(null);
        }
        
        try {
            // employee_id 처리
            String employeeIdStr = rs.getString("EMPLOYEE_ID");
            user.setEmployeeId(parseEmployeeId(employeeIdStr));
        } catch (SQLException e) {
            user.setEmployeeId(null);
        }
        
        try {
            user.setCreatedDate(rs.getTimestamp("CREATED_DATE"));
        } catch (SQLException e) {
            user.setCreatedDate(null);
        }
        
        try {
            user.setLastLogin(rs.getTimestamp("LAST_LOGIN_DATE"));
        } catch (SQLException e) {
            user.setLastLogin(null);
        }
        
        return user;
    }
    
    /**
     * 직원 ID 문자열을 Long으로 안전하게 변환
     */
    private Long parseEmployeeId(String employeeIdStr) {
        if (employeeIdStr == null) {
            return null;
        }
        
        if (employeeIdStr.matches("\\d+")) {
            return Long.valueOf(employeeIdStr);
        } else {
            // 문자열 직원ID의 경우 해시코드 사용
            return Long.valueOf(Math.abs(employeeIdStr.hashCode()));
        }
    }
    
    /**
     * 사용자 수 조회 (공통 로직)
     */
    private int getUserCount(String sql) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
            
        } catch (SQLException e) {
            System.err.println("[UserDAO] 사용자 수 조회 실패: " + e.getMessage());
        }
        
        return 0;
    }
    
    /**
     * 문자열이 null이거나 비어있는지 확인
     */
    private boolean isEmptyString(String str) {
        return str == null || str.trim().isEmpty();
    }
    
    /**
     * 부서명으로 부서 ID 조회
     */
    private int getDepartmentIdByName(Connection conn, String departmentName) throws SQLException {
        String sql = "SELECT department_id FROM departments WHERE dept_name = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, departmentName);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("department_id");
            }
        }
        return 0;
    }
    
    /**
     * 직급명으로 직급 ID 조회
     */
    private int getPositionIdByName(Connection conn, String positionName) throws SQLException {
        String sql = "SELECT position_id FROM positions WHERE position_name = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, positionName);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("position_id");
            }
        }
        return 0;
    }
    
    /**
     * 부서명에 따른 직원 ID 접두사 생성
     */
    private String generateEmployeeId(String department) {
        if (isEmptyString(department)) {
            department = "일반";
        }
        
        String prefix = switch (department.trim()) {
            case "내과" -> "INT";
            case "외과" -> "SUR";
            case "소아과" -> "PED";
            case "산부인과" -> "OB";
            case "정형외과" -> "ORT";
            case "신경과" -> "NEU";
            case "응급의학과" -> "EMR";
            case "마취과" -> "ANE";
            case "영상의학과" -> "RAD";
            case "병리과" -> "PAT";
            case "간호부" -> "NUR";
            case "약제부" -> "PHA";
            case "행정부" -> "ADM";
            case "IT부" -> "IT";
            case "인사부" -> "HR";
            case "재무부" -> "FIN";
            case "원무과" -> "ADM";
            case "검사실" -> "LAB";
            case "물리치료실" -> "PT";
            case "영양실" -> "NUT";
            case "시설관리" -> "FAC";
            default -> "EMP";
        };
        
        // 현재 시간 기반 고유 번호 생성
        long timestamp = System.currentTimeMillis();
        String uniqueNumber = String.format("%04d", timestamp % 10000);
        String employeeId = prefix + uniqueNumber;
        
        System.out.println("[UserDAO] 직원 ID 생성: " + department + " → " + employeeId);
        return employeeId;
    }
}
