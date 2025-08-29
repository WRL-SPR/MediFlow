package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.math.BigDecimal;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class Position {
    private Long positionId;
    private String positionName;
    private Integer positionLevel;
    private BigDecimal baseSalaryMin;
    private BigDecimal baseSalaryMax;
    private Integer authorityLevel;
    private String description;
    private String isActive;
    private Date createdDate;
    private Date updatedDate;
    private String createdBy;
    private String updatedBy;
    
    // 비즈니스 로직 메서드들 (Lombok이 생성하지 않으므로 유지)
    
    /**
     * 활성 상태 확인
     */
    public boolean isActive() {
        return "Y".equals(isActive);
    }
    
    /**
     * 시니어 레벨 확인 (레벨 5 이상)
     */
    public boolean isSenior() {
        return positionLevel != null && positionLevel >= 5;
    }
    
    /**
     * 매니저 레벨 확인 (레벨 4 이상)
     */
    public boolean isManager() {
        return positionLevel != null && positionLevel >= 4;
    }
    
    /**
     * 초급 레벨 확인 (레벨 2 이하)
     */
    public boolean isEntryLevel() {
        return positionLevel != null && positionLevel <= 2;
    }
    
    @Override
    public String toString() {
        return "Position{positionId=" + positionId + ", positionName='" + positionName + "', level=" + positionLevel + "}";
    }
}
