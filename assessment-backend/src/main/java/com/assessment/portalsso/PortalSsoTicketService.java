package com.assessment.portalsso;

import com.assessment.common.BusinessException;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

@Service
public class PortalSsoTicketService {

    private static final Logger log = LoggerFactory.getLogger(PortalSsoTicketService.class);
    private static final String EXPECTED_TYPE = "portal_sso";
    private static final String EXPECTED_AUD = "assessment";

    private final PortalSsoProperties properties;
    private final Key secretKey;
    /** jti -> expireAtMillis，防重放 */
    private final ConcurrentHashMap<String, Long> usedJti = new ConcurrentHashMap<>();

    public PortalSsoTicketService(PortalSsoProperties properties) {
        this.properties = properties;
        byte[] keyBytes = properties.getSecret().getBytes(StandardCharsets.UTF_8);
        if (keyBytes.length < 32) {
            byte[] padded = new byte[32];
            System.arraycopy(keyBytes, 0, padded, 0, Math.min(keyBytes.length, 32));
            keyBytes = padded;
        }
        this.secretKey = new SecretKeySpec(keyBytes, SignatureAlgorithm.HS256.getJcaName());
    }

    public PortalSsoIdentity consume(String ticket) {
        if (!properties.isEnabled()) {
            throw new BusinessException(503, "门户票据 SSO 未启用");
        }
        if (!StringUtils.hasText(ticket)) {
            throw new BusinessException(400, "缺少 ticket");
        }
        Claims claims;
        try {
            claims = Jwts.parserBuilder()
                    .setSigningKey(secretKey)
                    .build()
                    .parseClaimsJws(ticket.trim())
                    .getBody();
        } catch (Exception e) {
            log.warn("Invalid portal SSO ticket: {}", e.getMessage());
            throw new BusinessException(401, "门户票据无效或已过期");
        }

        String type = claims.get("type", String.class);
        if (!EXPECTED_TYPE.equals(type)) {
            throw new BusinessException(401, "门户票据类型无效");
        }
        if (!audienceMatches(claims)) {
            throw new BusinessException(401, "门户票据受众不匹配");
        }
        String username = claims.getSubject();
        if (!StringUtils.hasText(username)) {
            throw new BusinessException(401, "门户票据缺少用户名");
        }
        String jti = claims.getId();
        if (!StringUtils.hasText(jti)) {
            throw new BusinessException(401, "门户票据缺少 jti");
        }
        purgeExpired();
        Long prev = usedJti.putIfAbsent(jti, claims.getExpiration() != null
                ? claims.getExpiration().getTime()
                : System.currentTimeMillis() + properties.getTicketTtlSeconds() * 1000L);
        if (prev != null) {
            throw new BusinessException(401, "门户票据已使用");
        }

        String displayName = claims.get("displayName", String.class);
        Object uidObj = claims.get("uid");
        Long portalUid = null;
        if (uidObj instanceof Number) {
            portalUid = ((Number) uidObj).longValue();
        } else if (uidObj != null) {
            try {
                portalUid = Long.valueOf(uidObj.toString());
            } catch (NumberFormatException ignored) {
                // ignore
            }
        }
        List<String> roles = parseRoles(claims.get("roles"));
        return new PortalSsoIdentity(username, displayName, portalUid, roles);
    }

    private boolean audienceMatches(Claims claims) {
        Object aud = claims.get("aud");
        if (aud == null) {
            // jjwt 0.11 may expose via getAudience
            String audience = claims.getAudience();
            return EXPECTED_AUD.equals(audience);
        }
        if (aud instanceof String) {
            return EXPECTED_AUD.equals(aud);
        }
        if (aud instanceof Iterable) {
            for (Object o : (Iterable<?>) aud) {
                if (EXPECTED_AUD.equals(String.valueOf(o))) {
                    return true;
                }
            }
        }
        return false;
    }

    private List<String> parseRoles(Object rolesClaim) {
        if (rolesClaim == null) {
            return Collections.emptyList();
        }
        if (rolesClaim instanceof List) {
            return ((List<?>) rolesClaim).stream().map(String::valueOf).collect(Collectors.toList());
        }
        String raw = String.valueOf(rolesClaim).trim();
        if (!StringUtils.hasText(raw)) {
            return Collections.emptyList();
        }
        return Arrays.stream(raw.split(","))
                .map(String::trim)
                .filter(StringUtils::hasText)
                .collect(Collectors.toList());
    }

    private void purgeExpired() {
        long now = System.currentTimeMillis();
        for (Map.Entry<String, Long> e : usedJti.entrySet()) {
            if (e.getValue() != null && e.getValue() < now) {
                usedJti.remove(e.getKey(), e.getValue());
            }
        }
    }

    public static final class PortalSsoIdentity {
        private final String username;
        private final String displayName;
        private final Long portalUserId;
        private final List<String> portalRoles;

        public PortalSsoIdentity(String username, String displayName, Long portalUserId, List<String> portalRoles) {
            this.username = username;
            this.displayName = displayName;
            this.portalUserId = portalUserId;
            this.portalRoles = portalRoles == null ? Collections.emptyList() : portalRoles;
        }

        public String getUsername() { return username; }
        public String getDisplayName() { return displayName; }
        public Long getPortalUserId() { return portalUserId; }
        public List<String> getPortalRoles() { return portalRoles; }

        public boolean isPortalSystemAdmin() {
            return portalRoles.contains("SYSTEM_ADMIN");
        }
    }
}
