package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Payroll {
    private Long payrollId;            // 급여 ID (PRIMARY KEY)
    private Long employeeId;           // 직원 ID (FOREIGN KEY)
    private String employeeName;       // 직원명 (조인용)
    private String employeeNumber;     // 직원번호 (조인용)
    private String departmentName;     // 부서명 (조인용)
    private String positionName;       // 직책명 (조인용)
    
    private Integer payYear;           // 급여 년도
    private Integer payMonth;          // 급여 월
    
    private BigDecimal basePay;        // 기본급 (조정된 금액)
    private BigDecimal overtimePay;    // 초과근무수당
    private BigDecimal bonus;          // 상여금
    private BigDecimal totalDeduction; // 총 공제액
    private BigDecimal netPay;         // 실수령액
    
    private String status;             // 상태 (CALCULATED, APPROVED, PAID)
    
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
    private String createdBy;          // 생성자
    private String updatedBy;          // 수정자
    
    // 급여 계산에 필요한 추가 필드들 (DB에 저장되지 않음)
    private BigDecimal originalBaseSalary; // 원본 기본급 (employees 테이블에서)
    private Integer workingDays;       // 근무일수
    private BigDecimal allowances;     // 수당
    private BigDecimal incomeTax;      // 소득세
    private BigDecimal nationalPension; // 국민연금
    private BigDecimal healthInsurance; // 건강보험
    private BigDecimal employmentInsurance; // 고용보험
    
    // 총 지급액 계산 (JSP에서 사용)
    public BigDecimal getGrossPay() {
        BigDecimal total = basePay != null ? basePay : BigDecimal.ZERO;
        if (overtimePay != null) total = total.add(overtimePay);
        if (bonus != null) total = total.add(bonus);
        if (allowances != null) total = total.add(allowances);
        return total;
    }

    // PayrollServlet에서 사용하는 setId 메서드
    public void setId(Long id) {
        this.payrollId = id;
    }

    public Long getId() {
        return this.payrollId;
    }
    
    // 조정된 기본급 계산
    public BigDecimal getAdjustedBaseSalary() {
        if (originalBaseSalary == null || workingDays == null) {
            return basePay;
        }
        // 근무일수에 따른 기본급 조정 (22일 기준)
        return originalBaseSalary.multiply(BigDecimal.valueOf(workingDays))
                               .divide(BigDecimal.valueOf(22), 2, BigDecimal.ROUND_HALF_UP);
    }
}
