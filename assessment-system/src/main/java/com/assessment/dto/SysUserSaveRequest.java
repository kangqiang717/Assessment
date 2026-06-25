package com.assessment.dto;

import lombok.Data;

import java.util.List;

@Data
public class SysUserSaveRequest {

    private Long id;
    private String username;
    private String realName;
    private String phone;
    private String email;
    private Long orgId;
    private String position;
    private Integer status;
    private List<Long> roleIds;
}
