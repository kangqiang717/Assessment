package com.assessment.security;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Data
@Component
@ConfigurationProperties(prefix = "assessment.jwt")
public class JwtProperties {

    private String secret = "assessment-system-jwt-secret-key-2026-demo";
    private long expirationMs = 86400000L;
}
