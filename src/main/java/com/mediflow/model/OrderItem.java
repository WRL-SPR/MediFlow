package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class OrderItem {
    private Long orderItemId;          // 주문상세 ID (PRIMARY KEY)
    private Long orderId;              // 주문 ID (FOREIGN KEY)
    private Long itemId;               // 품목 ID (FOREIGN KEY)
    private String itemName;           // 품목명 (조인용)
    private String itemCode;           // 품목 코드 (조인용)
    private Integer quantity;          // 주문 수량
    private BigDecimal unitPrice;      // 단가
    private BigDecimal totalPrice;     // 총 가격 (quantity * unitPrice)
    private String status;             // 상태 (PENDING, CONFIRMED, DELIVERED, CANCELLED)
    private LocalDateTime deliveredAt; // 배송 완료 일시
    private String notes;              // 비고
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
    private String supplierName;       // 공급업체명 (조인용)
}
