package com.mediflow.dao;

import com.mediflow.model.Payroll;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;

/**
 * 급여 데이터 접근 객체 (새로운 payrolls 테이블 사용)
 */
public class PayrollDAO extends BaseDAO {

    /**
     * PDF 내보내기용 급여 목록 조회
     */
    public List<Map<String, Object>> getPayrollList(Integer payYear, Integer payMonth) {
        String sql = """
            SELECT e.employee_id, e.emp_no, e.name as employee_name, e.base_salary,
                   d.dept_name,
                                       CASE TO_CHAR(e.position_id)
                        WHEN '1' THEN '인턴'
                        WHEN '2' THEN '사원'
                        WHEN '3' THEN '주임'
                        WHEN '4' THEN '대리'
                        WHEN '5' THEN '과장'
                        WHEN '7' THEN '부장'
                        WHEN '8' THEN '이사'
                        ELSE '미정'
                    END as position_name,
                   COALESCE(p.base_pay, e.base_salary) as base_pay,
                   COALESCE(p.overtime_pay, 0) as overtime_pay,
                   COALESCE(p.bonus, 0) as bonus,
                   COALESCE(p.total_deduction, 0) as total_deduction,
                   COALESCE(p.net_pay, e.base_salary) as net_pay
            FROM employees e
            LEFT JOIN departments d ON e.department_id = d.department_id
            LEFT JOIN payrolls p ON e.employee_id = p.employee_id 
                AND p.pay_year = ? AND p.pay_month = ?
            WHERE e.is_active = 'Y' AND e.status = 'ACTIVE'
            ORDER BY e.emp_no ASC
            """;
        
        return selectList(sql, payYear, payMonth);
    }

    /**
     * 직원별 급여 정보 조회 (급여 계산용)
     */
    public List<Map<String, Object>> getEmployeePayrollInfo(String searchKeyword, String searchType,
                                                          Long departmentId, Integer payYear, Integer payMonth) {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT e.employee_id, e.emp_no, e.name, e.base_salary, ");
        sql.append("       e.department_id, e.position_id, e.employment_type, e.status, ");
        sql.append("       d.dept_name, d.dept_code, ");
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
        sql.append("       END as position_level, ");
        sql.append("       ? as pay_year, ? as pay_month, ");
        sql.append("       p.payroll_id, p.base_pay, p.overtime_pay, p.bonus, p.total_deduction, p.net_pay, ");
        sql.append("       p.created_date, ");
        sql.append("       COALESCE(p.status, 'NOT_CALCULATED') as payroll_status ");
        sql.append("FROM employees e ");
        sql.append("LEFT JOIN departments d ON e.department_id = d.department_id ");
        sql.append("LEFT JOIN payrolls p ON e.employee_id = p.employee_id ");
        sql.append("   AND p.pay_year = ? AND p.pay_month = ? ");
        sql.append("WHERE e.is_active = 'Y' AND e.status = 'ACTIVE' ");

        List<Object> params = new ArrayList<>();
        Integer searchYear = payYear != null ? payYear : LocalDate.now().getYear();
        Integer searchMonth = payMonth != null ? payMonth : LocalDate.now().getMonthValue();
        
        params.add(searchYear);
        params.add(searchMonth);
        params.add(searchYear);
        params.add(searchMonth);

        // 검색 조건 추가
        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            if ("name".equals(searchType)) {
                sql.append("AND e.name LIKE ? ");
                params.add("%" + searchKeyword + "%");
            } else if ("emp_no".equals(searchType)) {
                sql.append("AND e.emp_no LIKE ? ");
                params.add("%" + searchKeyword + "%");
            }
        }

        // 부서 필터
        if (departmentId != null && departmentId > 0) {
            sql.append("AND e.department_id = ? ");
            params.add(departmentId);
        }

        sql.append("ORDER BY e.emp_no ASC");

        return selectList(sql.toString(), params.toArray());
    }

    /**
     * 급여 계산
     */
    public Map<String, Object> calculatePayroll(Long employeeId, Integer payYear, Integer payMonth,
                                               Integer workingDays, BigDecimal overtimeHours,
                                               BigDecimal bonus, BigDecimal allowances) {
        
        System.out.println("=== PayrollDAO.calculatePayroll 시작 ===");
        System.out.println("입력 파라미터:");
        System.out.println("- employeeId: " + employeeId);
        System.out.println("- payYear: " + payYear);
        System.out.println("- payMonth: " + payMonth);
        System.out.println("- workingDays: " + workingDays);
        System.out.println("- overtimeHours: " + overtimeHours);
        System.out.println("- bonus: " + bonus);
        System.out.println("- allowances: " + allowances);
        
        // employeeId null 체크
        if (employeeId == null) {
            System.err.println("ERROR: employeeId가 null입니다!");
            throw new RuntimeException("직원 ID가 null입니다. 폼 데이터를 확인해주세요.");
        }
        
        // 1. 직원 정보 조회
        String employeeSql = """
            SELECT e.employee_id, e.name, e.base_salary, e.department_id, e.position_id,
                   d.dept_name, d.dept_code,
                   CASE TO_CHAR(e.position_id)
                       WHEN '1' THEN '인턴'
                       WHEN '2' THEN '사원'
                       WHEN '3' THEN '주임'
                       WHEN '4' THEN '대리'
                       WHEN '5' THEN '과장'
                       WHEN '7' THEN '부장'
                       WHEN '8' THEN '이사'
                       ELSE '미정'
                   END as position_name,
                   CASE TO_CHAR(e.position_id)
                       WHEN '1' THEN 1
                       WHEN '2' THEN 2
                       WHEN '3' THEN 3
                       WHEN '4' THEN 4
                       WHEN '5' THEN 5
                       WHEN '7' THEN 6
                       WHEN '8' THEN 7
                       ELSE 99
                   END as position_level
            FROM employees e
            LEFT JOIN departments d ON e.department_id = d.department_id
            WHERE e.employee_id = ? AND e.is_active = 'Y'
            """;
        
        System.out.println("직원 조회 SQL 실행: employeeId = " + employeeId);
        Optional<Map<String, Object>> employeeResult = selectOne(employeeSql, employeeId);
        if (!employeeResult.isPresent()) {
            throw new RuntimeException("직원 정보를 찾을 수 없습니다. ID: " + employeeId);
        }
        
        Map<String, Object> employee = employeeResult.get();
        BigDecimal baseSalary = (BigDecimal) employee.get("base_salary");
        
        System.out.println("원본 기본급: " + baseSalary);
        
        // 2. 근무일수에 따른 기본급 조정
        BigDecimal adjustedBaseSalary = baseSalary.multiply(BigDecimal.valueOf(workingDays))
                                                 .divide(BigDecimal.valueOf(22), 2, RoundingMode.HALF_UP);
        
        System.out.println("조정된 기본급: " + adjustedBaseSalary + " (근무일수: " + workingDays + "/22)");
        
        // 3. 시간당 임금 계산 (월 176시간 기준)
        BigDecimal hourlyRate = adjustedBaseSalary.divide(BigDecimal.valueOf(176), 2, RoundingMode.HALF_UP);
        
        // 4. 초과근무수당 자동 계산 (직급별 배율 적용)
        BigDecimal overtimePay = calculateAutomaticOvertimePay(employeeId, overtimeHours, adjustedBaseSalary);
        
        System.out.println("시간당 임금: " + hourlyRate);
        System.out.println("초과근무수당: " + overtimePay);
        
        // 5. 상여금 자동 계산 (기본급 기준 + 분기별 + 근속연수)
        BigDecimal automaticBonus = calculateAutomaticBonus(employeeId, baseSalary, payMonth);
        
        // 6. 수동 입력 상여금과 자동 계산 상여금 중 큰 값 사용
        BigDecimal finalBonus = (bonus != null && bonus.compareTo(automaticBonus) > 0) ? bonus : automaticBonus;
        
        System.out.println("자동 계산 상여금: " + automaticBonus);
        System.out.println("최종 상여금: " + finalBonus);
        
        // 7. 총 급여 계산
        BigDecimal grossPay = adjustedBaseSalary.add(overtimePay).add(finalBonus);
        if (allowances != null) grossPay = grossPay.add(allowances);
        
        // 데이터베이스 컬럼 크기 제한 (NUMBER(10,2) = 최대 99,999,999.99)
        BigDecimal maxAmount = new BigDecimal("99999999.99");
        if (adjustedBaseSalary.compareTo(maxAmount) > 0) {
            adjustedBaseSalary = maxAmount;
            System.out.println("[경고] 기본급이 최대값을 초과하여 제한됨: " + maxAmount);
        }
        if (overtimePay.compareTo(maxAmount) > 0) {
            overtimePay = maxAmount;
            System.out.println("[경고] 초과근무수당이 최대값을 초과하여 제한됨: " + maxAmount);
        }
        if (finalBonus.compareTo(maxAmount) > 0) {
            finalBonus = maxAmount;
            System.out.println("[경고] 상여금이 최대값을 초과하여 제한됨: " + maxAmount);
        }
        if (grossPay.compareTo(maxAmount) > 0) {
            grossPay = maxAmount;
            System.out.println("[경고] 총 급여가 최대값을 초과하여 제한됨: " + maxAmount);
        }
        
        System.out.println("총 급여: " + grossPay);
        
        // 6. 공제액 계산 (조정된 기본급 기준)
        Map<String, BigDecimal> deductions = calculateDeductions(adjustedBaseSalary);
        BigDecimal totalDeduction = deductions.get("total");
        
        System.out.println("공제액 계산 (기준: " + adjustedBaseSalary + ")");
        System.out.println("국민연금: " + deductions.get("nationalPension"));
        System.out.println("건강보험: " + deductions.get("healthInsurance"));
        System.out.println("고용보험: " + deductions.get("employmentInsurance"));
        System.out.println("소득세: " + deductions.get("incomeTax"));
        System.out.println("총 공제액: " + totalDeduction);
        
        // 7. 실수령액 계산
        BigDecimal netPay = grossPay.subtract(totalDeduction);
        if (netPay.compareTo(maxAmount) > 0) {
            netPay = maxAmount;
            System.out.println("[경고] 실수령액이 최대값을 초과하여 제한됨: " + maxAmount);
        }
        
        System.out.println("실수령액: " + netPay);
        
        // 8. 결과 반환
        Map<String, Object> result = new HashMap<>();
        result.put("employeeId", employeeId);
        result.put("employeeName", employee.get("name"));
        result.put("departmentName", employee.get("dept_name"));
        result.put("positionName", employee.get("position_name"));
        result.put("originalBaseSalary", baseSalary);
        result.put("adjustedBaseSalary", adjustedBaseSalary);
        result.put("workingDays", workingDays);
        result.put("overtimeHours", overtimeHours);
        result.put("hourlyRate", hourlyRate);
        result.put("overtimePay", overtimePay);
        result.put("bonus", bonus != null ? bonus : BigDecimal.ZERO);
        result.put("allowances", allowances != null ? allowances : BigDecimal.ZERO);
        result.put("grossPay", grossPay);
        result.put("nationalPension", deductions.get("nationalPension"));
        result.put("healthInsurance", deductions.get("healthInsurance"));
        result.put("employmentInsurance", deductions.get("employmentInsurance"));
        result.put("incomeTax", deductions.get("incomeTax"));
        result.put("totalDeduction", totalDeduction);
        result.put("netPay", netPay);
        
        System.out.println("=== PayrollDAO.calculatePayroll 완료 ===");
        
        return result;
    }

    /**
     * 근무일수 자동 계산 (입사일 기반, 주말/공휴일 제외)
     */
    public int calculateWorkingDays(Long employeeId, int payYear, int payMonth) {
        try {
            // 1. 직원의 입사일 조회
            String hireDateSql = "SELECT hire_date FROM employees WHERE employee_id = ?";
            Optional<Map<String, Object>> hireDateResult = selectOne(hireDateSql, employeeId);
            
            if (!hireDateResult.isPresent()) {
                System.out.println("[PayrollDAO] 직원 정보를 찾을 수 없습니다: " + employeeId);
                return 22; // 기본값 반환
            }
            
            Object hireDateObj = hireDateResult.get().get("hire_date");
            if (hireDateObj == null) {
                System.out.println("[PayrollDAO] 입사일이 null입니다: " + employeeId);
                return 22; // 기본값 반환
            }
            
            // 2. 해당 월의 첫날과 마지막날 계산
            LocalDate monthStart = LocalDate.of(payYear, payMonth, 1);
            LocalDate monthEnd = monthStart.withDayOfMonth(monthStart.lengthOfMonth());
            
            // 3. 입사일을 LocalDate로 변환 (Timestamp 또는 Date 모두 처리)
            LocalDate hireLocalDate;
            if (hireDateObj instanceof java.sql.Timestamp) {
                hireLocalDate = ((java.sql.Timestamp) hireDateObj).toLocalDateTime().toLocalDate();
            } else if (hireDateObj instanceof java.sql.Date) {
                hireLocalDate = ((java.sql.Date) hireDateObj).toLocalDate();
            } else {
                System.out.println("[PayrollDAO] 예상치 못한 날짜 타입: " + hireDateObj.getClass());
                return 22; // 기본값 반환
            }
            
            // 4. 근무 시작일 결정 (입사일과 월 첫날 중 늦은 날)
            LocalDate workStartDate = hireLocalDate.isAfter(monthStart) ? hireLocalDate : monthStart;
            
            // 5. 근무일수 계산 (주말 제외)
            int workingDays = 0;
            LocalDate currentDate = workStartDate;
            
            while (!currentDate.isAfter(monthEnd)) {
                // 주말이 아닌 경우만 카운트 (월요일=1, 일요일=7)
                if (currentDate.getDayOfWeek().getValue() <= 5) {
                    workingDays++;
                }
                currentDate = currentDate.plusDays(1);
            }
            
            System.out.println("[PayrollDAO] 근무일수 자동 계산 결과:");
            System.out.println("- 직원ID: " + employeeId);
            System.out.println("- 급여년월: " + payYear + "-" + payMonth);
            System.out.println("- 입사일: " + hireLocalDate);
            System.out.println("- 근무시작일: " + workStartDate);
            System.out.println("- 근무종료일: " + monthEnd);
            System.out.println("- 계산된 근무일수: " + workingDays);
            
            return workingDays > 0 ? workingDays : 22; // 최소 1일 이상 보장
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 근무일수 계산 중 오류: " + e.getMessage());
            e.printStackTrace();
            return 22; // 오류 시 기본값 반환
        }
    }

    /**
     * 초과근무수당 자동 계산 (직급별 배율 적용)
     */
    public BigDecimal calculateAutomaticOvertimePay(Long employeeId, BigDecimal overtimeHours, BigDecimal adjustedBaseSalary) {
        try {
            // 1. 직원의 직급 정보 조회 (EmployeeDAO와 동일한 방식 사용)
            String positionSql = """
                SELECT e.position_id,
                       CASE TO_CHAR(e.position_id)
                           WHEN '1' THEN '인턴'
                           WHEN '2' THEN '사원'
                           WHEN '3' THEN '대리'
                           WHEN '4' THEN '과장'
                           WHEN '5' THEN '부장'
                           ELSE '미정'
                       END as position_name
                FROM employees e
                WHERE e.employee_id = ?
                """;
            
            Optional<Map<String, Object>> positionResult = selectOne(positionSql, employeeId);
            if (!positionResult.isPresent()) {
                System.out.println("[PayrollDAO] 직원 직급 정보를 찾을 수 없습니다: " + employeeId);
                return BigDecimal.ZERO;
            }
            
            String positionName = (String) positionResult.get().get("position_name");
            
            // 2. 직급별 초과근무 배율 결정
            BigDecimal overtimeRate = getOvertimeRateByPosition(positionName);
            
            // 3. 시간당 임금 계산 (기존 방식 유지)
            BigDecimal hourlyRate = adjustedBaseSalary.divide(BigDecimal.valueOf(176), 2, RoundingMode.HALF_UP);
            
            // 4. 초과근무수당 계산
            BigDecimal overtimePay = BigDecimal.ZERO;
            if (overtimeHours != null && overtimeHours.compareTo(BigDecimal.ZERO) > 0) {
                overtimePay = hourlyRate.multiply(overtimeHours).multiply(overtimeRate);
            }
            
            System.out.println("[PayrollDAO] 초과근무수당 자동 계산:");
            System.out.println("- 직원ID: " + employeeId);
            System.out.println("- 직급: " + positionName);
            System.out.println("- 배율: " + overtimeRate);
            System.out.println("- 시간당 임금: " + hourlyRate);
            System.out.println("- 초과근무시간: " + overtimeHours);
            System.out.println("- 계산된 초과근무수당: " + overtimePay);
            
            return overtimePay;
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 초과근무수당 계산 중 오류: " + e.getMessage());
            e.printStackTrace();
            return BigDecimal.ZERO;
        }
    }
    
    /**
     * 상여금 자동 계산 (기본급 기준 + 분기별 + 근속연수)
     */
    public BigDecimal calculateAutomaticBonus(Long employeeId, BigDecimal baseSalary, int payMonth) {
        try {
            // 1. 기본 상여금 (기본급의 50%)
            BigDecimal basicBonus = baseSalary.multiply(BigDecimal.valueOf(0.5));
            
            // 2. 분기별 상여금 (3, 6, 9, 12월에 기본급의 10%)
            BigDecimal quarterlyBonus = BigDecimal.ZERO;
            if (payMonth % 3 == 0) {
                quarterlyBonus = baseSalary.multiply(BigDecimal.valueOf(0.1));
            }
            
            // 3. 근속 연수 보너스
            BigDecimal lengthOfServiceBonus = calculateLengthOfServiceBonus(employeeId, baseSalary);
            
            // 4. 직급별 상여금 보너스
            BigDecimal positionBonus = calculatePositionBasedBonus(employeeId, baseSalary);
            
            BigDecimal totalBonus = basicBonus.add(quarterlyBonus).add(lengthOfServiceBonus).add(positionBonus);
            
            System.out.println("[PayrollDAO] 상여금 자동 계산:");
            System.out.println("- 직원ID: " + employeeId);
            System.out.println("- 기본급: " + baseSalary);
            System.out.println("- 기본 상여금: " + basicBonus);
            System.out.println("- 분기별 상여금: " + quarterlyBonus);
            System.out.println("- 근속 보너스: " + lengthOfServiceBonus);
            System.out.println("- 직급 보너스: " + positionBonus);
            System.out.println("- 총 상여금: " + totalBonus);
            
            return totalBonus;
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 상여금 계산 중 오류: " + e.getMessage());
            e.printStackTrace();
            return BigDecimal.ZERO;
        }
    }
    
    /**
     * 근속 연수 보너스 계산
     */
    private BigDecimal calculateLengthOfServiceBonus(Long employeeId, BigDecimal baseSalary) {
        try {
            // 1. 입사일 조회
            String hireDateSql = "SELECT hire_date FROM employees WHERE employee_id = ?";
            Optional<Map<String, Object>> hireDateResult = selectOne(hireDateSql, employeeId);
            
            if (!hireDateResult.isPresent()) {
                return BigDecimal.ZERO;
            }
            
            Object hireDateObj = hireDateResult.get().get("hire_date");
            if (hireDateObj == null) {
                return BigDecimal.ZERO;
            }
            
            // 2. 근속 연수 계산 (Timestamp 또는 Date 모두 처리)
            LocalDate hireLocalDate;
            if (hireDateObj instanceof java.sql.Timestamp) {
                hireLocalDate = ((java.sql.Timestamp) hireDateObj).toLocalDateTime().toLocalDate();
            } else if (hireDateObj instanceof java.sql.Date) {
                hireLocalDate = ((java.sql.Date) hireDateObj).toLocalDate();
            } else {
                System.out.println("[PayrollDAO] 예상치 못한 날짜 타입: " + hireDateObj.getClass());
                return BigDecimal.ZERO;
            }
            LocalDate currentDate = LocalDate.now();
            int yearsOfService = (int) java.time.temporal.ChronoUnit.YEARS.between(hireLocalDate, currentDate);
            
            // 3. 근속 보너스 (연차당 2%, 최대 10년)
            if (yearsOfService > 0) {
                int bonusYears = Math.min(yearsOfService, 10); // 최대 10년
                return baseSalary.multiply(BigDecimal.valueOf(bonusYears * 0.02));
            }
            
            return BigDecimal.ZERO;
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 근속 보너스 계산 중 오류: " + e.getMessage());
            return BigDecimal.ZERO;
        }
    }
    
    /**
     * 직급별 상여금 보너스 계산
     */
    private BigDecimal calculatePositionBasedBonus(Long employeeId, BigDecimal baseSalary) {
        try {
            // 1. 직급 정보 조회 (EmployeeDAO와 동일한 방식 사용)
            String positionSql = """
                SELECT e.position_id,
                       CASE TO_CHAR(e.position_id)
                           WHEN '1' THEN '인턴'
                           WHEN '2' THEN '사원'
                           WHEN '3' THEN '대리'
                           WHEN '4' THEN '과장'
                           WHEN '5' THEN '부장'
                           ELSE '미정'
                       END as position_name
                FROM employees e
                WHERE e.employee_id = ?
                """;
            
            Optional<Map<String, Object>> positionResult = selectOne(positionSql, employeeId);
            if (!positionResult.isPresent()) {
                return BigDecimal.ZERO;
            }
            
            String positionName = (String) positionResult.get().get("position_name");
            
            // 2. 직급별 상여금 비율 적용
            BigDecimal bonusRate = getBonusRateByPosition(positionName);
            
            return baseSalary.multiply(bonusRate);
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 직급별 상여금 계산 중 오류: " + e.getMessage());
            return BigDecimal.ZERO;
        }
    }
    
    /**
     * 직급별 상여금 비율 반환
     */
    private BigDecimal getBonusRateByPosition(String positionName) {
        if (positionName == null) return BigDecimal.valueOf(0.1);
        
        switch (positionName) {
            case "부장": return BigDecimal.valueOf(0.25); // 기본급의 25%
            case "과장": return BigDecimal.valueOf(0.2); // 기본급의 20%
            case "대리": return BigDecimal.valueOf(0.15); // 기본급의 15%
            case "사원": return BigDecimal.valueOf(0.1); // 기본급의 10%
            case "인턴": return BigDecimal.valueOf(0.05); // 기본급의 5%
            default: return BigDecimal.valueOf(0.1);
        }
    }

    /**
     * 직급별 초과근무 배율 반환
     */
    private BigDecimal getOvertimeRateByPosition(String positionName) {
        if (positionName == null) return BigDecimal.valueOf(1.5);
        
        switch (positionName) {
            case "부장": return BigDecimal.valueOf(1.3);
            case "과장": return BigDecimal.valueOf(1.4);
            case "대리": return BigDecimal.valueOf(1.5);
            case "사원": return BigDecimal.valueOf(1.5); // 기본 배율
            case "인턴": return BigDecimal.valueOf(1.6); // 인턴은 높은 배율
            default: return BigDecimal.valueOf(1.5);
        }
    }

    /**
     * 공제액 계산
     */
    private Map<String, BigDecimal> calculateDeductions(BigDecimal baseSalary) {
        Map<String, BigDecimal> deductions = new HashMap<>();
        
        // 국민연금: 4.5%
        BigDecimal nationalPension = baseSalary.multiply(BigDecimal.valueOf(0.045))
                                              .setScale(0, RoundingMode.HALF_UP);
        
        // 건강보험: 3.43%
        BigDecimal healthInsurance = baseSalary.multiply(BigDecimal.valueOf(0.0343))
                                              .setScale(0, RoundingMode.HALF_UP);
        
        // 고용보험: 0.8%
        BigDecimal employmentInsurance = baseSalary.multiply(BigDecimal.valueOf(0.008))
                                                  .setScale(0, RoundingMode.HALF_UP);
        
        // 소득세: 3.0%
        BigDecimal incomeTax = baseSalary.multiply(BigDecimal.valueOf(0.03))
                                        .setScale(0, RoundingMode.HALF_UP);
        
        // 총 공제액
        BigDecimal total = nationalPension.add(healthInsurance)
                                        .add(employmentInsurance)
                                        .add(incomeTax);
        
        deductions.put("nationalPension", nationalPension);
        deductions.put("healthInsurance", healthInsurance);
        deductions.put("employmentInsurance", employmentInsurance);
        deductions.put("incomeTax", incomeTax);
        deductions.put("total", total);
        
        return deductions;
    }

    /**
     * 급여 저장
     */
    public boolean savePayroll(Payroll payroll) {
        try {
            String sql = """
                INSERT INTO payrolls (
                    employee_id, pay_year, pay_month, base_pay, overtime_pay, bonus, 
                    total_deduction, net_pay, status, created_by
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
            
            Object[] params = {
                payroll.getEmployeeId(),
                payroll.getPayYear(),
                payroll.getPayMonth(),
                payroll.getBasePay(),
                payroll.getOvertimePay(),
                payroll.getBonus(),
                payroll.getTotalDeduction(),
                payroll.getNetPay(),
                payroll.getStatus(),
                payroll.getCreatedBy()
            };
            
            System.out.println("[PayrollDAO] 급여 저장 시도:");
            System.out.println("- 직원ID: " + payroll.getEmployeeId());
            System.out.println("- 년월: " + payroll.getPayYear() + "/" + payroll.getPayMonth());
            System.out.println("- 기본급: " + payroll.getBasePay());
            System.out.println("- 상태: " + payroll.getStatus());
            
            int result = executeUpdate(sql, params);
            System.out.println("[PayrollDAO] 급여 저장 결과: " + (result > 0 ? "성공" : "실패"));
            return result > 0;
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 급여 저장 중 오류: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    /**
     * 급여 수정
     */
    public boolean updatePayroll(Payroll payroll) {
        String sql = """
            UPDATE payrolls SET 
                base_pay = ?, overtime_pay = ?, bonus = ?, 
                total_deduction = ?, net_pay = ?, status = ?, updated_by = ?
            WHERE payroll_id = ?
            """;
        
        Object[] params = {
            payroll.getBasePay(),
            payroll.getOvertimePay(),
            payroll.getBonus(),
            payroll.getTotalDeduction(),
            payroll.getNetPay(),
            payroll.getStatus(),
            payroll.getUpdatedBy(),
            payroll.getPayrollId()
        };
        
        return executeUpdate(sql, params) > 0;
    }

    /**
     * 급여 삭제
     */
    public boolean deletePayroll(Long payrollId) {
        String sql = "DELETE FROM payrolls WHERE payroll_id = ?";
        return executeUpdate(sql, payrollId) > 0;
    }

    /**
     * 급여 상세 조회
     */
    public Optional<Map<String, Object>> getPayrollById(Long payrollId) {
        String sql = """
            SELECT p.*, e.name as employee_name, e.emp_no,
                   d.dept_name,
                   CASE TO_CHAR(e.position_id)
                       WHEN '1' THEN '인턴'
                       WHEN '2' THEN '사원'
                       WHEN '3' THEN '대리'
                       WHEN '4' THEN '과장'
                       WHEN '5' THEN '부장'
                       ELSE '미정'
                   END as position_name
            FROM payrolls p
            LEFT JOIN employees e ON p.employee_id = e.employee_id
            LEFT JOIN departments d ON e.department_id = d.department_id
            WHERE p.payroll_id = ?
            """;
        
        return selectOne(sql, payrollId);
    }

    /**
     * 직원의 특정 년월 급여 조회
     */
    public Optional<Map<String, Object>> getPayrollByEmployeeAndPeriod(Long employeeId, Integer payYear, Integer payMonth) {
        String sql = """
            SELECT p.*, e.name as employee_name, e.emp_no, e.base_salary as original_base_salary,
                   d.dept_name,
                   CASE TO_CHAR(e.position_id)
                       WHEN '1' THEN '인턴'
                       WHEN '2' THEN '사원'
                       WHEN '3' THEN '대리'
                       WHEN '4' THEN '과장'
                       WHEN '5' THEN '부장'
                       ELSE '미정'
                   END as position_name
            FROM payrolls p
            LEFT JOIN employees e ON p.employee_id = e.employee_id
            LEFT JOIN departments d ON e.department_id = d.department_id
            WHERE p.employee_id = ? AND p.pay_year = ? AND p.pay_month = ?
            """;
        
        return selectOne(sql, employeeId, payYear, payMonth);
    }

    /**
     * 일괄 승인 가능한 급여 개수 조회
     */
    public int getApprovablePayrollCount(Integer payYear, Integer payMonth) {
        String sql = """
            SELECT COUNT(*) 
            FROM payrolls 
            WHERE pay_year = ? AND pay_month = ? AND status = 'CALCULATED'
            """;
        
        Optional<Map<String, Object>> result = selectOne(sql, payYear, payMonth);
        if (result.isPresent()) {
            Object count = result.get().get("COUNT(*)");
            if (count instanceof BigDecimal) {
                return ((BigDecimal) count).intValue();
            } else if (count instanceof Integer) {
                return (Integer) count;
            }
        }
        return 0;
    }

    /**
     * 일괄 승인 - 특정 년월의 모든 계산완료 급여를 승인 상태로 변경
     */
    public int approveAllPayrolls(Integer payYear, Integer payMonth, String updatedBy) {
        try {
            System.out.println("[PayrollDAO] 일괄 승인 시작:");
            System.out.println("- payYear: " + payYear);
            System.out.println("- payMonth: " + payMonth);
            System.out.println("- updatedBy: " + updatedBy);
            
            // 먼저 승인 가능한 급여 개수 확인
            int approvableCount = getApprovablePayrollCount(payYear, payMonth);
            System.out.println("- 승인 가능한 급여 개수: " + approvableCount);
            
            if (approvableCount == 0) {
                System.out.println("[PayrollDAO] 승인할 급여가 없습니다.");
                return 0;
            }
            
            String sql = """
                UPDATE payrolls 
                SET status = 'APPROVED', updated_by = ?, updated_date = SYSDATE
                WHERE pay_year = ? AND pay_month = ? AND status = 'CALCULATED'
                """;
            
            System.out.println("[PayrollDAO] 실행할 SQL: " + sql);
            
            int result = executeUpdate(sql, updatedBy, payYear, payMonth);
            System.out.println("[PayrollDAO] 일괄 승인 완료 - 업데이트된 행 수: " + result);
            
            return result;
            
        } catch (Exception e) {
            System.err.println("[PayrollDAO] 일괄 승인 중 오류: " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
    }

    /**
     * 모든 급여 조회 (일괄 승인용)
     */
    public List<Map<String, Object>> getAllPayrolls() {
        String sql = """
            SELECT p.*, e.name as employee_name, e.emp_no,
                   d.dept_name,
                   CASE TO_CHAR(e.position_id)
                       WHEN '1' THEN '인턴'
                       WHEN '2' THEN '사원'
                       WHEN '3' THEN '대리'
                       WHEN '4' THEN '과장'
                       WHEN '5' THEN '부장'
                       ELSE '미정'
                   END as position_name
            FROM payrolls p
            LEFT JOIN employees e ON p.employee_id = e.employee_id
            LEFT JOIN departments d ON e.department_id = d.department_id
            WHERE p.status = 'CALCULATED'
            ORDER BY p.pay_year DESC, p.pay_month DESC, e.name ASC
            """;
        
        return selectList(sql);
    }
}