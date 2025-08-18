package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Position {
    private Long positionId;           // 직책 ID (PRIMARY KEY)
    private String positionName;       // 직책명
    private String positionCode;       // 직책 코드
    private String description;        // 직책 설명
    private Integer level;             // 직급 레벨 (1~10)
    private BigDecimal baseSalary;     // 기본 급여
    private String responsibilities;   // 담당 업무
    private String requirements;       // 자격 요건
    private String status;             // 상태 (ACTIVE, INACTIVE)
    private Long departmentId;         // 소속 부서 ID (FOREIGN KEY)
    private String departmentName;     // 소속 부서명 (조인용)
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
    private Long createdBy;           // 생성자 ID
    private String createdByName;     // 생성자명 (조인용)
}
