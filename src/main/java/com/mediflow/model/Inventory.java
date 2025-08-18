package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Inventory {
    private Long inventoryId;           // 재고 ID (PRIMARY KEY)
    private Long itemId;                // 품목 ID (FOREIGN KEY)
    private String itemName;            // 품목명 (조인용)
    private Integer currentStock;       // 현재 재고량
    private Integer minStock;           // 최소 재고량
    private Integer maxStock;           // 최대 재고량
    private String location;            // 보관 위치
    private String status;              // 재고 상태 (NORMAL, LOW, OUT_OF_STOCK)
    private LocalDateTime lastUpdated;  // 최종 업데이트 일시
    private Long updatedBy;            // 업데이트한 직원 ID
    private String updatedByName;      // 업데이트한 직원명 (조인용)
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime expiryDate;  // 만료 일자
    private String notes;              // 비고
}
