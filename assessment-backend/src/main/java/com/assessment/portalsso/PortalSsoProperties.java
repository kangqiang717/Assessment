package com.assessment.portalsso;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Data
@Component
@ConfigurationProperties(prefix = "assessment.portal-sso")
public class PortalSsoProperties {

    private boolean enabled = true;
    /** 须与门户 app.portal-sso.secret 一致 */
    private String secret = "chengde-portal-assessment-sso-shared-secret-2026";
    private long ticketTtlSeconds = 60;
    private String defaultRoleCode = "ASSESS_USER";
    private String adminRoleCode = "PLATFORM_ADMIN";
}
