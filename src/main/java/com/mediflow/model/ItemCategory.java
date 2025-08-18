package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ItemCategory {
    private Long categoryId;           // 카테고리 ID (PRIMARY KEY)
    private String categoryCode;       // 카테고리 코드
    private String categoryName;       // 카테고리명
    private String description;        // 설명
    private Long parentCategoryId;     // 상위 카테고리 ID (self-reference)
    private String parentCategoryName; // 상위 카테고리명 (조인용)
    private Integer level;             // 카테고리 레벨 (1: 대분류, 2: 중분류, 3: 소분류)
    private String categoryPath;       // 카테고리 경로 (예: "의료기기/진단장비/혈압계")
    private Integer sortOrder;         // 정렬 순서
    private String status;             // 상태 (ACTIVE, INACTIVE)
    private String categoryType;       // 카테고리 유형 (MEDICAL, OFFICE, EQUIPMENT, CONSUMABLE)
    private Boolean requiresApproval;  // 승인 필요 여부
    private String managementLevel;    // 관리 수준 (HIGH, MEDIUM, LOW)
    private String storageCondition;   // 보관 조건
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
    private Long createdBy;           // 생성자 ID
    private String createdByName;     // 생성자명 (조인용)
}
