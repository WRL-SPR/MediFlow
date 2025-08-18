package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.math.BigDecimal;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Item {
    private Long itemId;
    private String itemCode;
    private String itemName;
    private Long categoryId;
    private String categoryName;
    private String unit;
    private BigDecimal unitCost;
    private Integer minStockLevel;
    private Integer maxStockLevel;
    private String itemType;
    private boolean isActive;
    private Date createdDate;
}
