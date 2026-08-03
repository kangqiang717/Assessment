package com.assessment.oauth2;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class OAuth2TokenResponse {

    private String accessToken;
    private String refreshToken;
    private String scope;
    private Long expiresIn;
}
