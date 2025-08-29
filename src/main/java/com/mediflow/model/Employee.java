package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Employee {
    
    // ========================================
    // 기본 정보 필드 (employees 테이블)
    // ========================================
    
    private Long employeeId;           // 직원 ID (PRIMARY KEY)
    private String empNo;              // 직원번호 (UNIQUE) - EMP000001 형식
    private String name;               // 이름
    private String email;              // 이메일
    private String phone;              // 전화번호
    private LocalDate hireDate;        // 입사일
    
    // 관계형 필드
    private Long departmentId;         // 부서 ID (FOREIGN KEY)
    private String positionId;         // 직급 코드 - 1, 2, 3, 4, 5
    
    // 급여 정보
    private BigDecimal baseSalary;     // 기본급
    
    // 고용 정보
    private String employmentType;     // 고용 형태 (FULL_TIME, PART_TIME, CONTRACT)
    private String status;             // 상태 (ACTIVE, INACTIVE)
    
    // 시스템 필드
    private LocalDateTime createdDate; // 생성 일시
    private LocalDateTime updatedDate; // 수정 일시 (추가!)
    
    // ========================================
    // 조인용 필드 (JOIN 결과에서 사용)
    // ========================================
    
    private String departmentName;     // 부서명 (departments.dept_name)
    private String positionName;       // 직급명 (positions.position_name)
    private String deptCode;           // 부서 코드 (departments.dept_code)
    private Integer positionLevel;     // 직급 레벨 (추가!)
    
    // ========================================
    // 비즈니스 로직 메서드
    // ========================================
    
    /**
     * 재직 상태 확인
     */
    public boolean isActive() {
        return "ACTIVE".equals(status);
    }
    
    // ========================================
    // ID 관련 메서드 (Servlet에서 사용)
    // ========================================
    
    public void setId(Long id) {
        this.employeeId = id;
    }

    public Long getId() {
        return this.employeeId;
    }
    
    // ========================================
    // 추가로 필요한 getter/setter (Lombok이 자동 생성하지만 명시적 추가)
    // ========================================
    
    /**
     * 수정 일시 설정 (updatedAt 호환)
     */
    public LocalDateTime getUpdatedAt() {
        return this.updatedDate;
    }
    
    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedDate = updatedAt;
    }
}