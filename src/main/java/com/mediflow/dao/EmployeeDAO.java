package com.mediflow.dao;

import com.mediflow.model.Employee;
import com.mediflow.model.Department;
import com.mediflow.model.Position;
import com.mediflow.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 직원 데이터 접근 객체
 * DBUtil을 사용하여 기존 DB 연결 방식과 통일
 */
public class EmployeeDAO {
    
    /**
     * 직원 ID로 조회
     */
    public Employee getEmployeeById(Long employeeId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, employeeId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToEmployee(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 직원 번호로 조회
     */
    public Employee getEmployeeByEmpNo(String empNo) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.emp_no = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, empNo);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToEmployee(rs);
                }
            }
        }
        
        return null;
    }
    
    /**
     * 직원 생성
     */
    public boolean createEmployee(Employee employee) throws SQLException {
        System.out.println("[EmployeeDAO] 직원 생성 시작: " + employee.getName());
        
        // Oracle에서는 CallableStatement를 사용하여 RETURNING 절 처리
        String sql = "BEGIN " +
                    "INSERT INTO employees (emp_no, name, email, phone, birth_date, hire_date, " +
                    "department_id, position_id, base_salary, employment_type, created_by) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) " +
                    "RETURNING employee_id INTO ?; " +
                    "END;";
        
        try (Connection conn = DBUtil.getConnection();
             java.sql.CallableStatement cstmt = conn.prepareCall(sql)) {
            
            System.out.println("[EmployeeDAO] SQL 준비 완료");
            
            cstmt.setString(1, employee.getEmpNo());
            cstmt.setString(2, employee.getName());
            cstmt.setString(3, employee.getEmail());
            cstmt.setString(4, employee.getPhone());
            cstmt.setDate(5, employee.getBirthDate() != null ? 
                new java.sql.Date(employee.getBirthDate().getTime()) : null);
            cstmt.setDate(6, new java.sql.Date(employee.getHireDate().getTime()));
            cstmt.setLong(7, employee.getDepartmentId());
            cstmt.setLong(8, employee.getPositionId());
            cstmt.setBigDecimal(9, employee.getBaseSalary());
            cstmt.setString(10, employee.getEmploymentType());
            cstmt.setString(11, employee.getCreatedBy());
            
            // Oracle OUT 파라미터 등록
            cstmt.registerOutParameter(12, java.sql.Types.NUMERIC);
            
            System.out.println("[EmployeeDAO] 파라미터 설정 완료, SQL 실행...");
            int result = cstmt.executeUpdate();
            System.out.println("[EmployeeDAO] SQL 실행 결과 (영향받은 행 수): " + result);
            
            if (result > 0) {
                // 생성된 employee_id 가져오기
                Long generatedId = cstmt.getLong(12);
                employee.setEmployeeId(generatedId);
                System.out.println("[EmployeeDAO] 생성된 직원 ID: " + generatedId);
                return true;
            }
        } catch (SQLException e) {
            System.out.println("[EmployeeDAO] SQL 오류 발생: " + e.getMessage());
            throw e;
        }
        
        System.out.println("[EmployeeDAO] 직원 생성 실패");
        return false;
    }
    
    /**
     * 이메일 중복 체크
     */
    public boolean isEmailExists(String email) throws SQLException {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }
        
        String sql = "SELECT COUNT(*) FROM employees WHERE email = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email.trim());
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    /**
     * 사번 중복 체크
     */
    public boolean isEmpNoExists(String empNo) throws SQLException {
        if (empNo == null || empNo.trim().isEmpty()) {
            return false;
        }
        
        String sql = "SELECT COUNT(*) FROM employees WHERE emp_no = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, empNo.trim());
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        
        return false;
    }
    
    /**
     * 모든 활성 직원 조회
     */
    public List<Employee> getAllActiveEmployees() throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                employees.add(mapResultSetToEmployee(rs));
            }
        }
        
        return employees;
    }
    
    /**
     * 부서별 직원 조회
     */
    public List<Employee> getEmployeesByDepartment(Long departmentId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.department_id = ? AND e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    employees.add(mapResultSetToEmployee(rs));
                }
            }
        }
        
        return employees;
    }
    
    /**
     * 직급별 직원 조회
     */
    public List<Employee> getEmployeesByPosition(Long positionId) throws SQLException {
        String sql = "SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level " +
                    "FROM employees e " +
                    "JOIN departments d ON e.department_id = d.department_id " +
                    "JOIN positions p ON e.position_id = p.position_id " +
                    "WHERE e.position_id = ? AND e.is_active = 'Y' ORDER BY e.name";
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    employees.add(mapResultSetToEmployee(rs));
                }
            }
        }
        
        return employees;
    }
    
    /**
     * 직원 수정
     */
    public boolean updateEmployee(Employee employee) throws SQLException {
        String sql = "UPDATE employees SET emp_no = ?, name = ?, email = ?, phone = ?, birth_date = ?, " +
                    "hire_date = ?, department_id = ?, position_id = ?, base_salary = ?, employment_type = ?, " +
                    "updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, employee.getEmpNo());
            pstmt.setString(2, employee.getName());
            pstmt.setString(3, employee.getEmail());
            pstmt.setString(4, employee.getPhone());
            pstmt.setDate(5, employee.getBirthDate() != null ? 
                new java.sql.Date(employee.getBirthDate().getTime()) : null);
            pstmt.setDate(6, new java.sql.Date(employee.getHireDate().getTime()));
            pstmt.setLong(7, employee.getDepartmentId());
            pstmt.setLong(8, employee.getPositionId());
            pstmt.setBigDecimal(9, employee.getBaseSalary());
            pstmt.setString(10, employee.getEmploymentType());
            pstmt.setString(11, employee.getUpdatedBy());
            pstmt.setLong(12, employee.getEmployeeId());
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 삭제 (비활성화)
     */
    public boolean deactivateEmployee(Long employeeId) throws SQLException {
        String sql = "UPDATE employees SET is_active = 'N', updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "SYSTEM");
            pstmt.setLong(2, employeeId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 퇴사 처리
     */
    public boolean terminateEmployee(Long employeeId, Date terminationDate, String reason) throws SQLException {
        String sql = "UPDATE employees SET termination_date = ?, status = 'TERMINATED', is_active = 'N', " +
                    "updated_date = SYSDATE, updated_by = ? WHERE employee_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setDate(1, new java.sql.Date(terminationDate.getTime()));
            pstmt.setString(2, "SYSTEM");
            pstmt.setLong(3, employeeId);
            
            return pstmt.executeUpdate() > 0;
        }
    }
    
    /**
     * 직원 수 조회
     */
    public int getEmployeeCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        
        return 0;
    }
    
    /**
     * 부서별 직원 수 조회
     */
    public int getEmployeeCountByDepartment(Long departmentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE department_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, departmentId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    /**
     * 직급별 직원 수 조회
     */
    public int getEmployeeCountByPosition(Long positionId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM employees WHERE position_id = ? AND is_active = 'Y'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setLong(1, positionId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        
        return 0;
    }
    
    /**
     * ResultSet을 Employee 객체로 매핑
     */
    private Employee mapResultSetToEmployee(ResultSet rs) throws SQLException {
        Employee employee = new Employee();
        
        employee.setEmployeeId(rs.getLong("employee_id"));
        employee.setEmpNo(rs.getString("emp_no"));
        employee.setName(rs.getString("name"));
        employee.setEmail(rs.getString("email"));
        employee.setPhone(rs.getString("phone"));
        employee.setBirthDate(rs.getDate("birth_date"));
        employee.setHireDate(rs.getDate("hire_date"));
        employee.setTerminationDate(rs.getDate("termination_date"));
        employee.setDepartmentId(rs.getLong("department_id"));
        employee.setPositionId(rs.getLong("position_id"));
        employee.setBaseSalary(rs.getBigDecimal("base_salary"));
        employee.setEmploymentType(rs.getString("employment_type"));
        employee.setStatus(rs.getString("status"));
        employee.setAddress(rs.getString("address"));
        employee.setEmergencyContact(rs.getString("emergency_contact"));
        employee.setIsActive(rs.getString("is_active"));
        employee.setCreatedDate(rs.getDate("created_date"));
        employee.setUpdatedDate(rs.getDate("updated_date"));
        employee.setCreatedBy(rs.getString("created_by"));
        employee.setUpdatedBy(rs.getString("updated_by"));
        
        // 조인된 정보 매핑 (컬럼이 존재하는 경우에만)
        try {
            employee.setDepartmentName(rs.getString("dept_name"));
            employee.setDepartmentCode(rs.getString("dept_code"));
            employee.setPositionName(rs.getString("position_name"));
            employee.setPositionLevel(rs.getInt("position_level"));
        } catch (SQLException e) {
            // 조인된 컬럼이 없는 경우 무시 (단일 테이블 조회 시)
            System.out.println("조인된 컬럼 정보 없음: " + e.getMessage());
        }
        
        return employee;
    }
    
    /**
     * 직원 검색 (검색어, 부서, 직급, 상태별 필터링)
     */
    public List<Employee> searchEmployees(String searchKeyword, String searchType, 
                                        Long departmentId, Long positionId, String status) throws SQLException {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT e.*, d.dept_name, d.dept_code, p.position_name, p.position_level ");
        sql.append("FROM employees e ");
        sql.append("JOIN departments d ON e.department_id = d.department_id ");
        sql.append("JOIN positions p ON e.position_id = p.position_id ");
        sql.append("WHERE 1=1 ");
        
        List<Object> params = new ArrayList<>();
        
        // 검색어 조건
        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            if ("name".equals(searchType)) {
                sql.append("AND e.name LIKE ? ");
                params.add("%" + searchKeyword.trim() + "%");
            } else if ("empNo".equals(searchType)) {
                sql.append("AND e.emp_no LIKE ? ");
                params.add("%" + searchKeyword.trim() + "%");
            } else if ("email".equals(searchType)) {
                sql.append("AND e.email LIKE ? ");
                params.add("%" + searchKeyword.trim() + "%");
            } else if ("phone".equals(searchType)) {
                sql.append("AND e.phone LIKE ? ");
                params.add("%" + searchKeyword.trim() + "%");
            } else {
                // 전체 검색 (이름, 사번, 이메일, 전화번호)
                sql.append("AND (e.name LIKE ? OR e.emp_no LIKE ? OR e.email LIKE ? OR e.phone LIKE ?) ");
                String searchPattern = "%" + searchKeyword.trim() + "%";
                params.add(searchPattern);
                params.add(searchPattern);
                params.add(searchPattern);
                params.add(searchPattern);
            }
        }
        
        // 부서 필터
        if (departmentId != null && departmentId > 0) {
            sql.append("AND e.department_id = ? ");
            params.add(departmentId);
        }
        
        // 직급 필터
        if (positionId != null && positionId > 0) {
            sql.append("AND e.position_id = ? ");
            params.add(positionId);
        }
        
        // 상태 필터
        if (status != null && !status.trim().isEmpty()) {
            sql.append("AND e.status = ? ");
            params.add(status.trim());
        } else {
            // 기본적으로 활성 상태만 조회
            sql.append("AND e.is_active = 'Y' AND e.status = 'ACTIVE' ");
        }
        
        sql.append("ORDER BY e.emp_no ASC");
        
        List<Employee> employees = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            // 파라미터 설정
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    employees.add(mapResultSetToEmployee(rs));
                }
            }
        }
        
        return employees;
    }
} 