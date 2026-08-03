package com.assessment.dto;

import lombok.Data;

@Data
public class AuthConfigResponse {

    private boolean oauth2Enabled;
    private boolean localLoginEnabled;
}
