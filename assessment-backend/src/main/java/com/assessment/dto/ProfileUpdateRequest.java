package com.assessment.dto;

import lombok.Data;

@Data
public class ProfileUpdateRequest {
    private String realName;
    private String email;
    private String phone;
    private String position;
}
