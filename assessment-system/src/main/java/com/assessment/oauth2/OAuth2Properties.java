package com.assessment.oauth2;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Data
@Component
@ConfigurationProperties(prefix = "assessment.oauth2")
public class OAuth2Properties {

    private boolean enabled = false;
    private String clientId = "";
    private String clientSecret = "";
    private String scope = "super";
    /** 0=AES decrypt, 1=plain JSON */
    private int isEncrypted = 0;
    private String defaultRoleCode = "ASSESS_USER";
    private boolean localLoginEnabled = true;
    private String authorizationUri = "";
    private String accessTokenUri = "";
    private String logoutUri = "";
    private String userInfoUri = "";
    private String callbackUrl = "";
    private String frontendIndexUrl = "";
    private String frontendLoginUrl = "";
    /** IdP 单点登出完成后的回跳地址；为空则使用 frontendLoginUrl */
    private String logoutGotoUrl = "";
}
