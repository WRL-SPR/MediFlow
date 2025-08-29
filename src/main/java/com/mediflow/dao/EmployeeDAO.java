package com.mediflow.dao;

import com.mediflow.model.Employee;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * 직원 DAO (employees 테이블 사용)
 * BaseDAO의 selectList / selectOne / executeUpdate 사용
 */
public class EmployeeDAO extends BaseDAO {

    /*
     * ========================= 목록 / 단건 조회 =========================
     */
	
	/**
	 * 디버깅용: 직원 테이블 기본 정보 확인
	 */
	public void debugEmployeeTable() {
	    System.out.println("=== 직원 테이블 디버깅 ===");
	    
	    try {
	        // 1. 테이블 존재 및 기본 정보 확인
	        String countSql = "SELECT COUNT(*) as total FROM employees";
	        Optional<Map<String, Object>> countResult = selectOne(countSql);
	        
	        if (countResult.isPresent()) {
	            Object total = countResult.get().get("total");
	            System.out.println("직원 테이블 총 레코드 수: " + total);
	        }
	        
	        // 2. 상태별 직원 수 확인
	        String statusSql = "SELECT status, COUNT(*) as cnt FROM employees GROUP BY status";
	        List<Map<String, Object>> statusResults = selectList(statusSql);
	        System.out.println("상태별 직원 수:");
	        for (Map<String, Object> row : statusResults) {
	            System.out.println("- " + row.get("status") + ": " + row.get("cnt") + "명");
	        }
	        
	        // 3. 샘플 데이터 확인 (상위 5개)
	        String sampleSql = "SELECT employee_id, emp_no, name, status, department_id FROM employees ORDER BY employee_id LIMIT 5";
	        List<Map<String, Object>> sampleResults = selectList(sampleSql);
	        System.out.println("샘플 직원 데이터 (상위 5개):");
	        for (Map<String, Object> row : sampleResults) {
	            System.out.println("- ID:" + row.get("employee_id") + 
	                             " 사번:" + row.get("emp_no") + 
	                             " 이름:" + row.get("name") + 
	                             " 상태:" + row.get("status") +
	                             " 부서ID:" + row.get("department_id"));
	        }
	        
	        // 4. 부서 테이블 확인
	        System.out.println("=== 부서 테이블 디버깅 ===");
	        String deptSql = "SELECT department_id, dept_name, dept_code FROM departments LIMIT 5";
	        List<Map<String, Object>> deptResults = selectList(deptSql);
	        System.out.println("샘플 부서 데이터:");
	        for (Map<String, Object> row : deptResults) {
	            System.out.println("- ID:" + row.get("department_id") + 
	                             " 이름:" + row.get("dept_name") + 
	                             " 코드:" + row.get("dept_code"));
	        }
	        
	    } catch (Exception e) {
	        System.err.println("테이블 디버깅 중 오류: " + e.getMessage());
	        e.printStackTrace();
	    }
	}

    /**
     * 직원 전체 목록 조회 (상세 정보 포함)
     */
	public List<Employee> findAll() {
	    System.out.println("=== EmployeeDAO.findAll() 실행 ===");
	    
	    StringBuilder sql = new StringBuilder();
	    sql.append("SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, ");
	    sql.append("       e.department_id, e.position_id, e.base_salary, e.employment_type, ");
	    sql.append("       e.status, e.created_date, ");
	    sql.append("       COALESCE(d.dept_name, '부서없음') as dept_name, ");
	    sql.append("       COALESCE(d.dept_code, 'N/A') as dept_code, ");
	            sql.append("       CASE TO_CHAR(e.position_id) ");
        sql.append("           WHEN '1' THEN '인턴' ");
        sql.append("           WHEN '2' THEN '사원' ");
        sql.append("           WHEN '3' THEN '주임' ");
        sql.append("           WHEN '4' THEN '대리' ");
        sql.append("           WHEN '5' THEN '과장' ");
        sql.append("           WHEN '7' THEN '부장' ");
        sql.append("           WHEN '8' THEN '이사' ");
        sql.append("           ELSE '미정' ");
        sql.append("       END as position_name, ");
        sql.append("       CASE TO_CHAR(e.position_id) ");
        sql.append("           WHEN '1' THEN 1 ");
        sql.append("           WHEN '2' THEN 2 ");
        sql.append("           WHEN '3' THEN 3 ");
        sql.append("           WHEN '4' THEN 4 ");
        sql.append("           WHEN '5' THEN 5 ");
        sql.append("           WHEN '7' THEN 6 ");
        sql.append("           WHEN '8' THEN 7 ");
        sql.append("           ELSE 99 ");
        sql.append("       END as position_level ");
	    sql.append("FROM employees e ");
	    sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
	    sql.append("ORDER BY e.emp_no ASC");

	    System.out.println("실행할 SQL: " + sql.toString());
	    
	    try {
	        List<Map<String, Object>> rows = selectList(sql.toString());
	        System.out.println("조회된 raw 데이터 수: " + (rows != null ? rows.size() : "null"));
	        
	        if (rows == null || rows.isEmpty()) {
	            System.out.println("조회된 데이터가 없습니다.");
	            return new ArrayList<>();
	        }
	        
	        // 첫 번째 행 상세 출력
	        if (!rows.isEmpty()) {
	            Map<String, Object> firstRow = rows.get(0);
	            System.out.println("첫 번째 행 상세 데이터:");
	            for (Map.Entry<String, Object> entry : firstRow.entrySet()) {
	                System.out.println("  " + entry.getKey() + ": " + entry.getValue() + 
	                                 " (" + (entry.getValue() != null ? entry.getValue().getClass().getSimpleName() : "null") + ")");
	            }
	        }
	        
	        List<Employee> list = new ArrayList<>();
	        for (int i = 0; i < rows.size(); i++) {
	            try {
	                Map<String, Object> row = rows.get(i);
	                Employee employee = mapWithJoins(row);
	                if (employee != null) {
	                    list.add(employee);
	                    if (i == 0) { // 첫 번째 직원 매핑 결과 출력
	                        System.out.println("첫 번째 Employee 객체:");
	                        System.out.println("  ID: " + employee.getEmployeeId());
	                        System.out.println("  사번: " + employee.getEmpNo());
	                        System.out.println("  이름: " + employee.getName());
	                        System.out.println("  상태: " + employee.getStatus());
	                        System.out.println("  부서명: " + employee.getDepartmentName());
	                    }
	                } else {
	                    System.out.println("행 " + i + " 매핑 결과가 null입니다.");
	                }
	            } catch (Exception e) {
	                System.err.println("행 " + i + " 매핑 중 오류: " + e.getMessage());
	            }
	        }
	        
	        System.out.println("최종 Employee 리스트 크기: " + list.size());
	        return list;
	        
	    } catch (Exception e) {
	        System.err.println("findAll에서 오류 발생: " + e.getMessage());
	        e.printStackTrace();
	        return new ArrayList<>();
	    }
	}
	
	/**
	 * 부서 전체 목록을 조회 (드롭다운 용)
	 */
	

	/**
	 * 모든 직급 목록을 조회합니다. (직원 등록 폼에 필요)
	 */
	public List<Map<String, Object>> findAllPositions() {
	    String sql = "SELECT position_id AS positionId, position_name AS positionName FROM positions ORDER BY position_level";
	    
	    // 이전에 수정했던 selectList 메소드 호출 부분은 그대로 유지
	    return selectList(sql, new Object[0]);
	}
    /**
     * 조건별 직원 목록 조회 (검색, 필터링)
     */
	// EmployeeDAO.java의 findByConditions 메서드 수정

	    public List<Employee> findByConditions(String searchKeyword, String searchType,
	        Long departmentId, String positionId, String status) {
	    
	    System.out.println("=== EmployeeDAO findByConditions 디버깅 ===");
	    System.out.println("파라미터 - searchKeyword: " + searchKeyword);
	    System.out.println("파라미터 - searchType: " + searchType);
	    System.out.println("파라미터 - departmentId: " + departmentId);
	    System.out.println("파라미터 - positionId: " + positionId);
	    System.out.println("파라미터 - status: " + status);
	    
	    StringBuilder sql = new StringBuilder();
	    sql.append("SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, ");
	    sql.append("       e.department_id, e.position_id, e.base_salary, e.employment_type, ");
	    sql.append("       e.status, e.created_date, ");
	    sql.append("       COALESCE(d.dept_name, '부서없음') as dept_name, ");
	    sql.append("       COALESCE(d.dept_code, 'N/A') as dept_code, ");
	    sql.append("       CASE TO_CHAR(e.position_id) ");
	    sql.append("           WHEN '1' THEN '인턴' ");
	    sql.append("           WHEN '2' THEN '사원' ");
	    sql.append("           WHEN '3' THEN '대리' ");
	    sql.append("           WHEN '4' THEN '과장' ");
	    sql.append("           WHEN '5' THEN '부장' ");
	    sql.append("           ELSE '미정' ");
	    sql.append("       END as position_name, ");
	    sql.append("       CASE TO_CHAR(e.position_id) ");
	    sql.append("           WHEN '1' THEN 1 ");
	    sql.append("           WHEN '2' THEN 2 ");
	    sql.append("           WHEN '3' THEN 3 ");
	    sql.append("           WHEN '4' THEN 4 ");
	    sql.append("           WHEN '5' THEN 5 ");
	    sql.append("           ELSE 99 ");
	    sql.append("       END as position_level ");
	    sql.append("FROM employees e ");
	    sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
	    sql.append("WHERE 1=1 ");

	    List<Object> params = new ArrayList<>();

	    // 검색 조건 추가
	    if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
	        String keyword = searchKeyword.trim();
	        switch (searchType != null ? searchType : "name") {
	        case "empNo":
	            sql.append("AND UPPER(e.emp_no) LIKE UPPER(?) ");
	            params.add("%" + keyword + "%");
	            break;
	        case "email":
	            sql.append("AND UPPER(COALESCE(e.email, '')) LIKE UPPER(?) ");
	            params.add("%" + keyword + "%");
	            break;
	        case "phone":
	            sql.append("AND COALESCE(e.phone, '') LIKE ? ");
	            params.add("%" + keyword + "%");
	            break;
	        default: // name
	            sql.append("AND UPPER(e.name) LIKE UPPER(?) ");
	            params.add("%" + keyword + "%");
	            break;
	        }
	    }

	    if (departmentId != null && departmentId > 0) {
	        sql.append("AND e.department_id = ? ");
	        params.add(departmentId);
	    }

	    if (positionId != null && !positionId.trim().isEmpty()) {
	        sql.append("AND e.position_id = ? ");
	        params.add(positionId);
	    }

	    if (status != null && !status.trim().isEmpty() && !"ALL".equals(status)) {
	        sql.append("AND e.status = ? ");
	        params.add(status);
	    }

	    sql.append("ORDER BY e.emp_no ASC");

	    System.out.println("실행할 SQL: " + sql.toString());
	    System.out.println("파라미터: " + params);

	    try {
	        List<Map<String, Object>> rows = selectList(sql.toString(), params.toArray());
	        System.out.println("조회된 행 수: " + (rows != null ? rows.size() : "null"));
	        
	        if (rows == null) {
	            System.out.println("경고: selectList 결과가 null입니다.");
	            return new ArrayList<>();
	        }
	        
	        List<Employee> list = new ArrayList<>();
	        for (Map<String, Object> row : rows) {
	            try {
	                System.out.println("행 데이터 매핑 시작: " + row);
	                Employee employee = mapWithJoins(row);
	                if (employee != null) {
	                    list.add(employee);
	                    System.out.println("직원 매핑 성공: " + employee.getName() + " (" + employee.getEmpNo() + ")");
	                } else {
	                    System.out.println("경고: 매핑된 직원이 null입니다.");
	                }
	            } catch (Exception e) {
	                System.err.println("행 매핑 중 오류: " + e.getMessage());
	                // 오류가 있어도 계속 진행
	            }
	        }
	        
	        System.out.println("최종 변환된 Employee 객체 수: " + list.size());
	        return list;
	        
	    } catch (Exception e) {
	        System.err.println("findByConditions에서 SQL 실행 오류: " + e.getMessage());
	        e.printStackTrace();
	        return new ArrayList<>(); // 오류 시 빈 리스트 반환
	    }
	}

    /**
     * 직원 정보 조회 (조인 포함)
     */
	public Employee findById(Long id) {
	    System.out.println("[EmployeeDAO] findById 호출 - ID: " + id);
	            String sql = "SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, "
                + "       e.department_id, e.position_id, e.base_salary, e.employment_type, "
                + "       e.status, e.created_date, "
                + "       COALESCE(d.dept_name, '부서없음') as dept_name, "
                + "       COALESCE(d.dept_code, 'N/A') as dept_code, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN '인턴' "
                + "           WHEN '2' THEN '사원' "
                + "           WHEN '3' THEN '주임' "
                + "           WHEN '4' THEN '대리' "
                + "           WHEN '5' THEN '과장' "
                + "           WHEN '7' THEN '부장' "
                + "           WHEN '8' THEN '이사' "
                + "           ELSE '미정' "
                + "       END as position_name, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN 1 "
                + "           WHEN '2' THEN 2 "
                + "           WHEN '3' THEN 3 "
                + "           WHEN '4' THEN 4 "
                + "           WHEN '5' THEN 5 "
                + "           WHEN '7' THEN 6 "
                + "           WHEN '8' THEN 7 "
                + "           ELSE 99 "
                + "       END as position_level "
                + "FROM employees e "
                + "LEFT JOIN departments d ON e.department_id = d.department_id "
                + "WHERE e.employee_id = ?";
	    
	    System.out.println("[EmployeeDAO] 실행할 SQL: " + sql);

	    try {
	        Optional<Map<String, Object>> r = selectOne(sql, id);
	        if (r.isPresent()) {
	            Employee employee = mapWithJoins(r.get());
	            System.out.println("[EmployeeDAO] 직원 조회 성공: " + (employee != null ? employee.getName() : "null"));
	            return employee;
	        } else {
	            System.out.println("[EmployeeDAO] 직원을 찾을 수 없음 - ID: " + id);
	            return null;
	        }
	    } catch (Exception e) {
	        System.err.println("[EmployeeDAO] findById 오류: " + e.getMessage());
	        e.printStackTrace();
	        return null;
	    }
	}

    /**
     * 사번으로 직원 조회
     */
    public Employee findByEmpNo(String empNo) {
        String sql = "SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, "
                + "       e.department_id, e.position_id, e.base_salary, e.employment_type, "
                + "       e.status, e.created_date, "
                + "       COALESCE(d.dept_name, '부서없음') as dept_name, "
                + "       COALESCE(d.dept_code, 'N/A') as dept_code, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN '인턴' "
                + "           WHEN '2' THEN '사원' "
                + "           WHEN '3' THEN '대리' "
                + "           WHEN '4' THEN '과장' "
                + "           WHEN '5' THEN '부장' "
                + "           ELSE '미정' "
                + "       END as position_name, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN 1 "
                + "           WHEN '2' THEN 2 "
                + "           WHEN '3' THEN 3 "
                + "           WHEN '4' THEN 4 "
                + "           WHEN '5' THEN 5 "
                + "           ELSE 99 "
                + "       END as position_level "
                + "FROM employees e "
                + "LEFT JOIN departments d ON e.department_id = d.department_id "
                + "WHERE e.emp_no = ?";

        try {
            Optional<Map<String, Object>> r = selectOne(sql, empNo);
            return r.isPresent() ? mapWithJoins(r.get()) : null;
        } catch (Exception e) {
            System.err.println("[EmployeeDAO] findByEmpNo 오류: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    /**
     * 사번 존재 여부 확인
     */
    public boolean existsByEmpNo(String empNo) {
        String sql = "SELECT 1 FROM employees WHERE emp_no = ?";
        return selectOne(sql, empNo).isPresent();
    }

    /**
     * 이메일 존재 여부 확인 (중복 체크)
     */
    public boolean existsByEmail(String email) {
        if (email == null || email.trim().isEmpty())
            return false;
        String sql = "SELECT 1 FROM employees WHERE email = ?";
        return selectOne(sql, email).isPresent();
    }

    /**
     * 이메일 중복 체크 (수정 시 자기 제외)
     */
    public boolean existsByEmailExcludingId(String email, Long excludeId) {
        if (email == null || email.trim().isEmpty())
            return false;
        String sql = "SELECT 1 FROM employees WHERE email = ? AND employee_id != ?";
        return selectOne(sql, email, excludeId).isPresent();
    }

    /*
     * ========================= 등록 / 수정 / 삭제 =========================
     */

    /**
     * 직원 등록 (employees 테이블에 추가)
     */
    public Long insert(Employee e) {
        String sql = "INSERT INTO employees "
                + "(emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type, status, created_date, updated_date) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATE, SYSDATE)";

        // 디버깅: SQL과 파라미터 출력
        System.out.println("=== DAO INSERT 디버깅 ===");
        System.out.println("SQL: " + sql);

        // 파라미터 준비
        Object[] params = { 
                e.getEmpNo(), // 1
                e.getName(), // 2
                emptyToNull(e.getEmail()), // 3
                emptyToNull(e.getPhone()), // 4
                e.getHireDate() != null ? java.sql.Date.valueOf(e.getHireDate()) : null, // 5
                e.getDepartmentId(), // 6
                e.getPositionId() != null ? e.getPositionId() : "2", // 7 - 기본값을 "2" (사원)로 변경
                e.getBaseSalary() != null ? e.getBaseSalary() : BigDecimal.ZERO, // 8
                e.getEmploymentType() != null ? e.getEmploymentType() : "FULL_TIME", // 9
                e.getStatus() != null ? e.getStatus() : "ACTIVE" // 10
        };

        System.out.println("파라미터 개수: " + params.length);
        for (int i = 0; i < params.length; i++) {
            System.out.println("  [" + (i + 1) + "] " + params[i] + " ("
                    + (params[i] != null ? params[i].getClass().getSimpleName() : "null") + ")");
        }
        System.out.println("========================");

        try {
            int affected = executeUpdate(sql, params);

            if (affected > 0) {
                // 새로 생성된 employee_id 조회
                String selectSql = "SELECT employee_id FROM employees WHERE emp_no = ?";
                Optional<Map<String, Object>> result = selectOne(selectSql, e.getEmpNo());
                if (result.isPresent()) {
                    return ((Number) result.get().get("employee_id")).longValue();
                }
            }
            return null;
        } catch (Exception ex) {
            System.err.println("직원 등록 실패: " + ex.getMessage());
            ex.printStackTrace();
            throw new RuntimeException("직원 등록 중 오류가 발생했습니다: " + ex.getMessage(), ex);
        }
    }

    /**
     * 직원 정보 수정
     */
    public boolean update(Employee e) {
        System.out.println("=== EmployeeDAO.update() 디버깅 ===");
        System.out.println("수정할 직원 ID: " + e.getEmployeeId());
        System.out.println("사번: " + e.getEmpNo());
        System.out.println("이름: " + e.getName());
        System.out.println("이메일: " + e.getEmail());
        System.out.println("전화번호: " + e.getPhone());
        System.out.println("입사일: " + e.getHireDate());
        System.out.println("부서ID: " + e.getDepartmentId());
        System.out.println("직급ID: " + e.getPositionId());
        System.out.println("기본급: " + e.getBaseSalary());
        System.out.println("고용형태: " + e.getEmploymentType());
        System.out.println("상태: " + e.getStatus());
        
        String sql = "UPDATE employees SET "
                + "emp_no = ?, name = ?, email = ?, phone = ?, hire_date = ?, "
                + "department_id = ?, position_id = ?, base_salary = ?, employment_type = ?, "
                + "status = ?, updated_date = SYSDATE "
                + "WHERE employee_id = ?";

        Object[] params = { 
                e.getEmpNo(), // 1
                e.getName(), // 2
                emptyToNull(e.getEmail()), // 3
                emptyToNull(e.getPhone()), // 4
                e.getHireDate() != null ? java.sql.Date.valueOf(e.getHireDate()) : null, // 5
                e.getDepartmentId(), // 6
                e.getPositionId() != null ? e.getPositionId() : "2", // 7 - 기본값을 "2" (사원)로 변경
                e.getBaseSalary() != null ? e.getBaseSalary() : BigDecimal.ZERO, // 8
                e.getEmploymentType() != null ? e.getEmploymentType() : "FULL_TIME", // 9
                e.getStatus() != null ? e.getStatus() : "ACTIVE", // 10
                e.getEmployeeId() // 11
        };

        System.out.println("실행할 SQL: " + sql);
        System.out.println("파라미터 개수: " + params.length);
        for (int i = 0; i < params.length; i++) {
            System.out.println("  [" + (i + 1) + "] " + params[i] + " ("
                    + (params[i] != null ? params[i].getClass().getSimpleName() : "null") + ")");
        }
        System.out.println("========================");

        try {
            int affected = executeUpdate(sql, params);
            System.out.println("업데이트 영향받은 행 수: " + affected);
            return affected > 0;
        } catch (Exception ex) {
            System.err.println("직원 수정 실패: " + ex.getMessage());
            ex.printStackTrace();
            throw new RuntimeException("직원 수정 중 오류가 발생했습니다: " + ex.getMessage(), ex);
        }
    }

    /**
     * 직원 삭제 (논리 삭제 - 상태를 RESIGN으로 변경)
     */
    public boolean delete(Long id) {
        String sql = "UPDATE employees SET status = 'RESIGN', updated_date = SYSDATE WHERE employee_id = ?";
        try {
            int affected = executeUpdate(sql, id);
            return affected > 0;
        } catch (Exception ex) {
            System.err.println("직원 삭제 실패: " + ex.getMessage());
            ex.printStackTrace();
            throw new RuntimeException("직원 삭제 중 오류가 발생했습니다: " + ex.getMessage(), ex);
        }
    }

    /*
     * ========================= 페이징 / 통계 =========================
     */

    /**
     * 페이징 처리된 직원 목록 조회
     */
    /**
     * 1. findWithPaging() 메서드 수정 (350번째 줄 근처)
     */
    public List<Employee> findWithPaging(String searchKeyword, String searchType, String departmentId, String positionId,
            String status, int offset, int limit) {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, ");
        sql.append("       e.department_id, e.position_id, e.base_salary, e.employment_type, ");
        sql.append("       e.status, e.created_date, ");
        sql.append("       COALESCE(d.dept_name, '부서없음') as dept_name, ");
        sql.append("       COALESCE(d.dept_code, 'N/A') as dept_code, ");
        
        // 🔧 문자열 기반 직급 매핑 ('1'=인턴, '2'=사원, '3'=주임, '4'=대리, '5'=과장, '7'=부장, '8'=이사)
        sql.append("       CASE TO_CHAR(e.position_id) ");
        sql.append("           WHEN '1' THEN '인턴' ");
        sql.append("           WHEN '2' THEN '사원' ");
        sql.append("           WHEN '3' THEN '주임' ");
        sql.append("           WHEN '4' THEN '대리' ");
        sql.append("           WHEN '5' THEN '과장' ");
        sql.append("           WHEN '7' THEN '부장' ");
        sql.append("           WHEN '8' THEN '이사' ");
        sql.append("           ELSE '미정' ");
        sql.append("       END as position_name, ");
        sql.append("       CASE TO_CHAR(e.position_id) ");
        sql.append("           WHEN '1' THEN 1 ");
        sql.append("           WHEN '2' THEN 2 ");
        sql.append("           WHEN '3' THEN 3 ");
        sql.append("           WHEN '4' THEN 4 ");
        sql.append("           WHEN '5' THEN 5 ");
        sql.append("           WHEN '7' THEN 6 ");
        sql.append("           WHEN '8' THEN 7 ");
        sql.append("           ELSE 99 ");
        sql.append("       END as position_level ");
        
        sql.append("FROM employees e ");
        sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
        sql.append("WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            switch (searchType != null ? searchType : "name") {
            case "empNo":
                sql.append("AND UPPER(e.emp_no) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            case "email":
                sql.append("AND UPPER(e.email) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            case "phone":
                sql.append("AND e.phone LIKE ? ");
                params.add("%" + searchKeyword + "%");
                break;
            default: // name
                sql.append("AND UPPER(e.name) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            }
        }

        if (departmentId != null && !departmentId.trim().isEmpty()) {
            try {
                Long deptId = Long.valueOf(departmentId);
                if (deptId > 0) {
                    sql.append("AND e.department_id = ? ");
                    params.add(deptId);
                }
            } catch (NumberFormatException ex) {
                // 무시
            }
        }

        if (positionId != null && !positionId.trim().isEmpty()) {
            sql.append("AND e.position_id = ? ");
            params.add(positionId);
        }

        if (status != null && !status.trim().isEmpty() && !"ALL".equals(status)) {
            sql.append("AND e.status = ? ");
            params.add(status);
        }

        sql.append("ORDER BY e.emp_no ASC");

        String pagingSql = sql.toString() + " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        params.add(offset);
        params.add(limit);

        List<Map<String, Object>> rows = selectList(pagingSql, params.toArray());
        List<Employee> list = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            list.add(mapWithJoins(row));
        }
        return list;
    }

    /**
     * 전체 레코드 수 조회
     */
    public int getTotalCount(String searchKeyword, String searchType, String departmentId, String positionId, String status) {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT COUNT(*) as cnt FROM employees e ");
        sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
        sql.append("WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        // 검색 조건은 findWithPaging과 동일...
        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            switch (searchType != null ? searchType : "name") {
            case "empNo":
                sql.append("AND UPPER(e.emp_no) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            case "email":
                sql.append("AND UPPER(e.email) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            case "phone":
                sql.append("AND e.phone LIKE ? ");
                params.add("%" + searchKeyword + "%");
                break;
            default: // name
                sql.append("AND UPPER(e.name) LIKE UPPER(?) ");
                params.add("%" + searchKeyword + "%");
                break;
            }
        }

        if (departmentId != null && !departmentId.trim().isEmpty()) {
            try {
                Long deptId = Long.valueOf(departmentId);
                if (deptId > 0) {
                    sql.append("AND e.department_id = ? ");
                    params.add(deptId);
                }
            } catch (NumberFormatException ex) {
                // 무시
            }
        }

        if (positionId != null && !positionId.trim().isEmpty()) {
            sql.append("AND e.position_id = ? ");
            params.add(positionId);
        }

        if (status != null && !status.trim().isEmpty() && !"ALL".equals(status)) {
            sql.append("AND e.status = ? ");
            params.add(status);
        }

        try {
            Optional<Map<String, Object>> result = selectOne(sql.toString(), params.toArray());
            if (result.isPresent()) {
                Object cnt = result.get().get("cnt");
                if (cnt instanceof Number) {
                    return ((Number) cnt).intValue();
                }
            }
            return 0;
        } catch (Exception e) {
            System.err.println("전체 레코드 수 조회 실패: " + e.getMessage());
            return 0;
        }
    }

    /*
     * ========================= 드롭다운 옵션 (부서/직급) =========================
     */

    /**
     * 부서 옵션 조회 (JSP 드롭다운용)
     */
    public List<Map<String, Object>> getDepartmentOptions() {
        String sql = "SELECT department_id, dept_name, dept_code "
                + "FROM departments "
                + "WHERE is_active = 'Y' "
                + "ORDER BY dept_name";

        try {
            List<Map<String, Object>> result = selectList(sql);
            System.out.println("=== 부서 옵션 디버깅 ===");
            System.out.println("조회된 부서 수: " + (result != null ? result.size() : 0));
            if (result != null) {
                for (Map<String, Object> row : result) {
                    System.out.println("부서: " + row.get("department_id") + " | " + 
                                      row.get("dept_name") + " | " + row.get("dept_code"));
                }
            }
            System.out.println("===================");
            
            return result != null ? result : new ArrayList<>();
        } catch (Exception e) {
            System.err.println("부서 옵션 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 이번 달 신규 직원 수 조회
     */
    public int getNewEmployeesThisMonth() {
        String sql = "SELECT COUNT(*) as cnt FROM employees " +
                    "WHERE status = 'ACTIVE' " +
                    "AND EXTRACT(YEAR FROM created_date) = EXTRACT(YEAR FROM SYSDATE) " +
                    "AND EXTRACT(MONTH FROM created_date) = EXTRACT(MONTH FROM SYSDATE)";

        try {
            Optional<Map<String, Object>> result = selectOne(sql);
            if (result.isPresent()) {
                Object cnt = result.get().get("cnt");
                if (cnt instanceof Number) {
                    int count = ((Number) cnt).intValue();
                    System.out.println("[EmployeeDAO] 이번 달 신규 직원 수: " + count + "명");
                    return count;
                }
            }
            System.out.println("[EmployeeDAO] 이번 달 신규 직원 수: 0명");
            return 0;
        } catch (Exception e) {
            System.err.println("[EmployeeDAO] 이번 달 신규 직원 수 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * 직급 옵션 조회 (JSP 드롭다운용)
     */
    public List<Map<String, Object>> getPositionOptions() {
        // 기본 직급 코드들 (실제 DB positions 테이블과 매칭)
        List<Map<String, Object>> result = new ArrayList<>();
        
        String[] rankCodes = {"1", "2", "3", "4", "5", "7", "8"};
        String[] rankNames = {"인턴", "사원", "주임", "대리", "과장", "부장", "이사"};
        int[] rankLevels = {1, 2, 3, 4, 5, 6, 7};
        
        for (int i = 0; i < rankCodes.length; i++) {
            Map<String, Object> position = new HashMap<>();
            position.put("position_id", rankCodes[i]);
            position.put("position_name", rankNames[i]);
            position.put("position_level", rankLevels[i]);
            result.add(position);
        }
        
        return result;
    }

    /**
     * 활성 직원 옵션 조회 (다른 모듈에서 사용)
     */
    public List<Map<String, Object>> getEmployeeOptions() {
        String sql = "SELECT e.employee_id as employee_id, e.emp_no as emp_no, e.name as name, "
                + "       d.dept_name as dept_name, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN '인턴' "
                + "           WHEN '2' THEN '사원' "
                + "           WHEN '3' THEN '대리' "
                + "           WHEN '4' THEN '과장' "
                + "           WHEN '5' THEN '부장' "
                + "           ELSE '미정' "
                + "       END as position_name "
                + "FROM employees e "
                + "LEFT JOIN departments d ON e.department_id = d.department_id "
                + "WHERE e.status = 'ACTIVE' "
                + "ORDER BY e.name";
        
        try {
            return selectList(sql);
        } catch (Exception e) {
            System.err.println("활성 직원 옵션 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 부서별 직원 옵션 조회
     */
    public List<Map<String, Object>> getEmployeeOptionsByDepartment(Long departmentId) {
        String sql = "SELECT e.employee_id as employee_id, e.emp_no as emp_no, e.name as name, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN '인턴' "
                + "           WHEN '2' THEN '사원' "
                + "           WHEN '3' THEN '주임' "
                + "           WHEN '4' THEN '대리' "
                + "           WHEN '5' THEN '과장' "
                + "           WHEN '7' THEN '부장' "
                + "           WHEN '8' THEN '이사' "
                + "           ELSE '미정' "
                + "       END as position_name, "
                + "       CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN 1 "
                + "           WHEN '2' THEN 2 "
                + "           WHEN '3' THEN 3 "
                + "           WHEN '4' THEN 4 "
                + "           WHEN '5' THEN 5 "
                + "           WHEN '7' THEN 6 "
                + "           WHEN '8' THEN 7 "
                + "           ELSE 99 "
                + "       END as position_level "
                + "FROM employees e "
                + "WHERE e.department_id = ? AND e.status = 'ACTIVE' "
                + "ORDER BY e.name";
        
        try {
            return selectList(sql, departmentId);
        } catch (Exception e) {
            System.err.println("부서별 직원 옵션 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /*
     * ========================= 통계 및 집계 메소드 =========================
     */

    /**
     * 부서별 직원 수 집계
     */
    public List<Map<String, Object>> getEmployeeCountByDepartment() {
        try {
            String sql = "SELECT d.dept_name as department_name, "
                    + "       NVL(COUNT(e.employee_id), 0) as employee_count "
                    + "FROM departments d "
                    + "LEFT JOIN employees e ON d.department_id = e.department_id AND e.status = 'ACTIVE' "
                    + "WHERE d.is_active = 'Y' "
                    + "GROUP BY d.department_id, d.dept_name "
                    + "ORDER BY d.dept_name";
            
            List<Map<String, Object>> result = selectList(sql);
            System.out.println("[EmployeeDAO] 부서별 직원 수 조회 결과: " + (result != null ? result.size() : 0) + "개");
            if (result != null && !result.isEmpty()) {
                for (Map<String, Object> row : result) {
                    System.out.println("[EmployeeDAO] 부서 데이터: " + row);
                }
            } else {
                System.out.println("[EmployeeDAO] 부서별 직원 수 조회 결과가 비어있습니다.");
            }
            return result != null ? result : new ArrayList<>();
        } catch (Exception e) {
            System.err.println("[EmployeeDAO] 부서별 직원 수 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 직급별 직원 수 집계
     */
    public List<Map<String, Object>> getEmployeeCountByPosition() {
        String sql = "SELECT CASE TO_CHAR(e.position_id) "
                + "           WHEN '1' THEN '인턴' "
                + "           WHEN '2' THEN '사원' "
                + "           WHEN '3' THEN '대리' "
                + "           WHEN '4' THEN '과장' "
                + "           WHEN '5' THEN '부장' "
                + "           ELSE '미정' "
                + "       END as position_name, "
                + "       COUNT(e.employee_id) as employee_count, "
                + "       AVG(e.base_salary) as avg_salary "
                + "FROM employees e "
                + "WHERE e.status = 'ACTIVE' "
                + "GROUP BY e.position_id "
                + "ORDER BY employee_count DESC";
        
        try {
            return selectList(sql);
        } catch (Exception e) {
            System.err.println("직급별 직원 수 집계 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 고용형태별 직원 수 집계
     */
    public List<Map<String, Object>> getEmployeeCountByEmploymentType() {
        String sql = "SELECT employment_type as employment_type, "
                + "       COUNT(*) as employee_count "
                + "FROM employees "
                + "WHERE status = 'ACTIVE' "
                + "GROUP BY employment_type "
                + "ORDER BY employee_count DESC";
        
        try {
            return selectList(sql);
        } catch (Exception e) {
            System.err.println("고용형태별 직원 수 집계 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * 월별 입사자 통계 (최근 12개월)
     */
    public List<Map<String, Object>> getMonthlyHireStatistics() {
        String sql = "SELECT TO_CHAR(hire_date, 'YYYY-MM') AS hire_month, "
                + "       COUNT(*) AS hire_count "
                + "FROM employees "
                + "WHERE hire_date >= ADD_MONTHS(SYSDATE, -12) "
                + "GROUP BY TO_CHAR(hire_date, 'YYYY-MM') "
                + "ORDER BY hire_month DESC";
        
        try {
            return selectList(sql);
        } catch (Exception e) {
            System.err.println("월별 입사자 통계 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /*
     * ========================= 유틸리티 메소드 =========================
     */

    /**
     * Map을 Employee 객체로 변환 (조인 결과 포함)
     */
    private Employee mapWithJoins(Map<String, Object> row) {
        try {
            if (row == null) {
                System.err.println("mapWithJoins: 입력 데이터가 null입니다.");
                return null;
            }
            
            System.out.println("[EmployeeDAO] mapWithJoins 시작 - 입력 데이터: " + row);
            
            Employee e = new Employee();
            
            // 기본 필드 매핑
            e.setEmployeeId(getLong(row, "employee_id"));
            e.setEmpNo(getString(row, "emp_no"));
            e.setName(getString(row, "name"));
            e.setEmail(getString(row, "email"));
            e.setPhone(getString(row, "phone"));
            e.setHireDate(getLocalDate(row, "hire_date"));
            e.setDepartmentId(getLong(row, "department_id"));
            e.setPositionId(getString(row, "position_id"));
            e.setBaseSalary(getBigDecimal(row, "base_salary"));
            e.setEmploymentType(getString(row, "employment_type"));
            e.setStatus(getString(row, "status"));
            e.setCreatedDate(getLocalDateTime(row, "created_date"));
            
            // updated_date는 현재 시간으로 설정
            e.setUpdatedDate(java.time.LocalDateTime.now());
            
            // 조인된 필드 매핑 (별칭 사용)
            e.setDepartmentName(getString(row, "dept_name"));
            e.setDeptCode(getString(row, "dept_code"));
            e.setPositionName(getString(row, "position_name"));
            e.setPositionLevel(getInteger(row, "position_level"));
            
            // 필수 필드 검증
            if (e.getName() == null || e.getName().trim().isEmpty()) {
                System.err.println("mapWithJoins: 직원 이름이 null이거나 비어있습니다.");
                return null;
            }
            
            System.out.println("mapWithJoins 완료 - 직원: " + e.getName() + ", 부서: " + e.getDepartmentName() + ", 직급: " + e.getPositionName());
            
            return e;
        } catch (Exception ex) {
            System.err.println("mapWithJoins 오류: " + ex.getMessage());
            ex.printStackTrace();
            return null;
        }
    }

    // 유틸리티 메소드들
    private Long getLong(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            if (value instanceof Number) {
                return ((Number) value).longValue();
            } else if (value instanceof String && !((String) value).trim().isEmpty()) {
                return Long.parseLong(((String) value).trim());
            }
        } catch (Exception e) {
            System.err.println("Long 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
        }
        return null;
    }

    private String getString(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            return value != null ? value.toString().trim() : null;
        } catch (Exception e) {
            System.err.println("String 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
            return null;
        }
    }

    private LocalDate getLocalDate(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            if (value instanceof java.sql.Date) {
                return ((java.sql.Date) value).toLocalDate();
            } else if (value instanceof java.sql.Timestamp) {
                return ((java.sql.Timestamp) value).toLocalDateTime().toLocalDate();
            } else if (value instanceof String) {
                return LocalDate.parse((String) value);
            }
        } catch (Exception e) {
            System.err.println("날짜 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
        }
        return null;
    }

    private LocalDateTime getLocalDateTime(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            if (value instanceof java.sql.Timestamp) {
                return ((java.sql.Timestamp) value).toLocalDateTime();
            } else if (value instanceof java.sql.Date) {
                return ((java.sql.Date) value).toLocalDate().atStartOfDay();
            }
        } catch (Exception e) {
            System.err.println("날짜시간 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
        }
        return null;
    }

    private BigDecimal getBigDecimal(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            if (value instanceof BigDecimal) {
                return (BigDecimal) value;
            } else if (value instanceof Number) {
                return new BigDecimal(value.toString());
            } else if (value instanceof String && !((String) value).trim().isEmpty()) {
                return new BigDecimal(((String) value).trim());
            }
        } catch (Exception e) {
            System.err.println("BigDecimal 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
        }
        return null;
    }

    private Integer getInteger(Map<String, Object> row, String key) {
        Object value = row.get(key);
        try {
            if (value instanceof Number) {
                return ((Number) value).intValue();
            } else if (value instanceof String && !((String) value).trim().isEmpty()) {
                return Integer.parseInt(((String) value).trim());
            }
        } catch (Exception e) {
            System.err.println("Integer 변환 오류 - key: " + key + ", value: " + value + ", 오류: " + e.getMessage());
        }
        return null;
    }

    private String emptyToNull(String s) {
        return (s != null && !s.trim().isEmpty()) ? s.trim() : null;
    }

    /**
     * 부서 옵션 조회 (DepartmentDAO 사용 권장)
     * @deprecated DepartmentDAO.getDepartmentOptions() 사용을 권장합니다.
     */
    @Deprecated
    public List<Map<String, Object>> findAllDepartments() {
        String sql = "SELECT department_id as department_id, dept_name as dept_name, dept_code as dept_code " +
                    "FROM departments " +
                    "WHERE is_active = 'Y' " +
                    "ORDER BY dept_name";
        
        try {
            List<Map<String, Object>> result = selectList(sql);
            System.out.println("부서 데이터 조회 성공: " + (result != null ? result.size() : 0) + "개");
            return result != null ? result : new ArrayList<>();
        } catch (Exception e) {
            System.err.println("부서 데이터 조회 실패: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>(); // null 대신 빈 리스트
        }
    }

	/**
	 * 활성 직원 목록 조회
	 */
	public List<Employee> getAllActiveEmployees() {
		try {
			String sql = "SELECT e.employee_id, e.emp_no, e.name, e.email, e.phone, e.hire_date, "
					+ "       e.department_id, e.position_id, e.base_salary, e.employment_type, "
					+ "       e.status, e.created_date, "
					+ "       COALESCE(d.dept_name, '부서없음') as dept_name, "
					+ "       COALESCE(d.dept_code, 'N/A') as dept_code, "
					+ "       CASE TO_CHAR(e.position_id) "
					+ "           WHEN '1' THEN '인턴' "
					+ "           WHEN '2' THEN '사원' "
					+ "           WHEN '3' THEN '주임' "
					+ "           WHEN '4' THEN '대리' "
					+ "           WHEN '5' THEN '과장' "
					+ "           WHEN '7' THEN '부장' "
					+ "           WHEN '8' THEN '이사' "
					+ "           ELSE '미정' "
					+ "       END as position_name, "
					+ "       CASE TO_CHAR(e.position_id) "
					+ "           WHEN '1' THEN 1 "
					+ "           WHEN '2' THEN 2 "
					+ "           WHEN '3' THEN 3 "
					+ "           WHEN '4' THEN 4 "
					+ "           WHEN '5' THEN 5 "
					+ "           WHEN '7' THEN 6 "
					+ "           WHEN '8' THEN 7 "
					+ "           ELSE 99 "
					+ "       END as position_level "
					+ "FROM employees e "
					+ "LEFT JOIN departments d ON e.department_id = d.department_id "
					+ "WHERE e.status = 'ACTIVE' "
					+ "ORDER BY e.emp_no ASC";
			
			List<Map<String, Object>> rows = selectList(sql);
			List<Employee> employees = new ArrayList<>();
			
			if (rows != null) {
				for (Map<String, Object> row : rows) {
					Employee employee = mapWithJoins(row);
					if (employee != null) {
						employees.add(employee);
					}
				}
			}
			
			return employees;
		} catch (Exception e) {
			System.err.println("활성 직원 목록 조회 실패: " + e.getMessage());
			e.printStackTrace();
			return new ArrayList<>();
		}
	}
	
	/**
	 * 직원 상태 업데이트 (소프트 삭제용)
	 * @param employeeId 직원 ID
	 * @param status 새로운 상태 (ACTIVE, LEAVE, RESIGN)
	 * @return 업데이트 성공 여부
	 */
	public boolean updateEmployeeStatus(Long employeeId, String status) {
		System.out.println("[EmployeeDAO] updateEmployeeStatus 시작 - ID: " + employeeId + ", 상태: " + status);
		
		try {
			String sql = "UPDATE employees SET status = ?, updated_date = SYSDATE WHERE employee_id = ?";
			
			int result = executeUpdate(sql, status, employeeId);
			
			System.out.println("[EmployeeDAO] 상태 업데이트 결과: " + result + "행 영향");
			
			return result > 0;
			
		} catch (Exception e) {
			System.err.println("[EmployeeDAO] 직원 상태 업데이트 실패: " + e.getMessage());
			e.printStackTrace();
			return false;
		}
	}
}