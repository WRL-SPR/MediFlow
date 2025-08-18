package com.mediflow.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Supplier {
    private Long supplierId;           // 공급업체 ID (PRIMARY KEY)
    private String supplierCode;       // 공급업체 코드
    private String supplierName;       // 공급업체명
    private String businessNumber;     // 사업자등록번호
    private String contactPerson;      // 담당자명
    private String phoneNumber;        // 전화번호
    private String email;              // 이메일
    private String address;            // 주소
    private String detailAddress;      // 상세 주소
    private String zipCode;            // 우편번호
    private String website;            // 웹사이트
    private String category;           // 카테고리 (MEDICAL, OFFICE, EQUIPMENT, etc.)
    private String status;             // 상태 (ACTIVE, INACTIVE, SUSPENDED)
    private String paymentTerms;       // 결제 조건
    private Integer creditRating;      // 신용 등급 (1~5)
    private String notes;              // 비고
    private LocalDateTime contractStartDate; // 계약 시작일
    private LocalDateTime contractEndDate;   // 계약 종료일
    private LocalDateTime createdAt;   // 생성 일시
    private LocalDateTime updatedAt;   // 수정 일시
}
