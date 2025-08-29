package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.math.BigDecimal;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Department {
    private Long departmentId;
    private String deptCode;
    private String deptName;
    private String deptType;
    private BigDecimal budget;
    private Long managerId;
    private String managerName;
    private String description;
    private Long parentDeptId;
    private boolean isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
}
