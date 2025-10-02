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
    
    private LocalDate payPeriodStart;  // 급여 대상 기간 시작
    private LocalDate payPeriodEnd;    // 급여 대상 기간 종료
    private LocalDate payDate;         // 급여 지급일
    
    private BigDecimal baseSalary;     // 기본급
    private BigDecimal overtimePay;    // 초과근무수당
    private BigDecimal holidayPay;     // 휴일근무수당
    private BigDecimal nightPay;       // 야간근무수당
    private BigDecimal allowances;     // 각종 수당 (식대, 교통비 등)
    private BigDecimal bonus;          // 보너스
    private BigDecimal grossPay;       // 총 지급액
    
    private BigDecimal incomeTax;      // 소득세
    private BigDecimal nationalPension; // 국민연금
    private BigDecimal healthInsurance; // 건강보험
    private BigDecimal employmentInsurance; // 고용보험
    private BigDecimal longTermCareInsurance; // 장기요양보험
    private BigDecimal otherDeductions; // 기타 공제
    private BigDecimal totalDeductions; // 총 공제액
    
    private BigDecimal netPay;         // 실수령액 (grossPay - totalDeductions)
    
    private Integer workingDays;       // 근무일수
    private BigDecimal workingHours;   // 근무시간
    private BigDecimal overtimeHours;  // 초과근무시간
    
    private String paymentMethod;      // 지급방법 (BANK_TRANSFER, CASH, CHECK)
    private String bankAccount;        // 계좌번호
    private String status;             // 상태 (DRAFT, APPROVED, PAID, CANCELLED)
    private String notes;              // 비고
    
    private LocalDateTime approvedAt;  // 승인 일시
    private Long approvedBy;          // 승인자 ID
    private String approvedByName;    // 승인자명 (조인용)
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
    
    // 누락된 getter/setter 메서드들 추가
    public Integer getPayYear() { return payPeriodStart != null ? payPeriodStart.getYear() : null; }
    public Integer getPayMonth() { return payPeriodStart != null ? payPeriodStart.getMonthValue() : null; }
    public BigDecimal getBasePay() { return baseSalary; }
    public BigDecimal getTotalDeduction() { return totalDeductions; }
    public String getCreatedBy() { return null; } // 임시 구현
    public String getUpdatedBy() { return null; } // 임시 구현
    
    public void setPayYear(Integer year) { 
        if (year != null) {
            if (payPeriodStart != null) {
                payPeriodStart = payPeriodStart.withYear(year);
            } else {
                // payPeriodStart가 null이면 현재 날짜로 초기화 후 년도 설정
                payPeriodStart = LocalDate.now().withYear(year);
            }
        }
    }
    public void setPayMonth(Integer month) { 
        if (month != null) {
            if (payPeriodStart != null) {
                payPeriodStart = payPeriodStart.withMonth(month);
            } else {
                // payPeriodStart가 null이면 현재 날짜로 초기화 후 월 설정
                payPeriodStart = LocalDate.now().withMonth(month);
            }
        }
    }
    public void setBasePay(BigDecimal basePay) { this.baseSalary = basePay; }
    public void setTotalDeduction(BigDecimal totalDeduction) { this.totalDeductions = totalDeduction; }
    public void setCreatedBy(String createdBy) { /* 임시 구현 */ }
    public void setUpdatedBy(String updatedBy) { /* 임시 구현 */ }
    
    // 추가로 필요한 getter/setter 메서드들
    public Long getPayrollId() { return payrollId; }
    public void setPayrollId(Long payrollId) { this.payrollId = payrollId; }
    
    public Long getEmployeeId() { return employeeId; }
    public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
    
    public BigDecimal getOvertimePay() { return overtimePay; }
    public void setOvertimePay(BigDecimal overtimePay) { this.overtimePay = overtimePay; }
    
    public BigDecimal getBonus() { return bonus; }
    public void setBonus(BigDecimal bonus) { this.bonus = bonus; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public BigDecimal getNetPay() { return netPay; }
    public void setNetPay(BigDecimal netPay) { this.netPay = netPay; }
}
