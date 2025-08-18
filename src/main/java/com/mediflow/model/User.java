package com.mediflow.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class User {
    private Long userId;
    private String username;
    private String password;
    private String role;
    private Long employeeId;
    private String employeeName;
    private boolean isActive;
    private Date lastLogin;
    private Date createdDate;
}
