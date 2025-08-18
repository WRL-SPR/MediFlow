package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Order {
    private Long orderId;
    private String orderNo;
    private Long departmentId;
    private String departmentName;
    private Long supplierId;
    private String supplierName;
    private Long orderedBy;
    private String ordererName;
    private Long approvedBy;
    private String approverName;
    private Date orderDate;
    private Date requiredDate;
    private Date approvedDate;
    private String status;
    private BigDecimal totalAmount;
    private String notes;
    private Date createdDate;
}
