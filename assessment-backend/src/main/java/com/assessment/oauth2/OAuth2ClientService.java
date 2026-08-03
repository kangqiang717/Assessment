package com.assessment.oauth2;

import com.assessment.common.BusinessException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestTemplate;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.MessageFormat;
import java.util.concurrent.ThreadLocalRandom;

@Service
public class OAuth2ClientService {

    private static final Logger log = LoggerFactory.getLogger(OAuth2ClientService.class);
    private static final String RANDOM_CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";

    private final OAuth2Properties properties;
    private final OAuth2StateStore stateStore;
    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper;

    public OAuth2ClientService(OAuth2Properties properties,
                               OAuth2StateStore stateStore,
                               RestTemplate restTemplate,
                               ObjectMapper objectMapper) {
        this.properties = properties;
        this.stateStore = stateStore;
        this.restTemplate = restTemplate;
        this.objectMapper = objectMapper;
    }

    public String buildAuthorizationUrl(String redirectUrl) {
        String status = randomStatus(6);
        stateStore.save(status);
        String callback = StringUtils.hasText(redirectUrl) ? redirectUrl : properties.getCallbackUrl();
        return MessageFormat.format(
                properties.getAuthorizationUri(),
                properties.getClientId(),
                status,
                callback,
                properties.getCallbackUrl());
    }

    public OAuth2UserInfo handleCallback(String code, String status, String currentRequestUrl) {
        if (!stateStore.validateAndRemove(status)) {
            throw new BusinessException(401, "OAuth2 状态码无效");
        }
        String accessToken = exchangeAccessToken(code, currentRequestUrl);
        return fetchUserInfo(accessToken);
    }

    public String buildLogoutUrl(String gotoUrl) {
        String encodedGoto;
        try {
            encodedGoto = URLEncoder.encode(
                    gotoUrl != null ? gotoUrl : "", StandardCharsets.UTF_8.name());
        } catch (UnsupportedEncodingException e) {
            encodedGoto = "";
        }
        // 不用 MessageFormat：避免对已编码 URL 中的 % / 特殊字符产生意外替换
        String template = properties.getLogoutUri();
        if (!StringUtils.hasText(template)) {
            throw new BusinessException("OAuth2 logout-uri 未配置");
        }
        return template
                .replace("{0}", properties.getClientId() != null ? properties.getClientId() : "")
                .replace("{1}", encodedGoto);
    }

    private String exchangeAccessToken(String code, String redirectUri) {
        String tokenUrl = MessageFormat.format(
                properties.getAccessTokenUri(),
                "",
                properties.getClientId(),
                properties.getClientSecret(),
                code,
                redirectUri);
        log.debug("OAuth2 token URL: {}", tokenUrl.replace(properties.getClientSecret(), "***"));
        try {
            String body = restTemplate.getForObject(tokenUrl, String.class);
            JsonNode root = objectMapper.readTree(body);
            if (!root.path("success").asBoolean(false)) {
                throw new BusinessException(401, "获取 Access Token 失败");
            }
            JsonNode data = root.path("data");
            String token = data.path("access_token").asText(null);
            if (!StringUtils.hasText(token)) {
                throw new BusinessException(401, "Access Token 为空");
            }
            return token;
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("OAuth2 token exchange failed", e);
            throw new BusinessException(401, "OAuth2 换票失败");
        }
    }

    private OAuth2UserInfo fetchUserInfo(String accessToken) {
        String userUrl = MessageFormat.format(
                properties.getUserInfoUri(),
                accessToken,
                String.valueOf(properties.getIsEncrypted()));
        try {
            String body = restTemplate.getForObject(userUrl, String.class);
            JsonNode root = objectMapper.readTree(body);
            if (!root.path("success").asBoolean(false)) {
                throw new BusinessException(401, "获取用户信息失败");
            }
            String userJson;
            if (properties.getIsEncrypted() == 1) {
                JsonNode dataNode = root.path("data");
                userJson = dataNode.isObject() ? dataNode.toString() : dataNode.asText();
            } else {
                userJson = AesUtil.decoder16(root.path("data").asText(), properties.getClientSecret());
            }
            if (!StringUtils.hasText(userJson)) {
                throw new BusinessException(401, "用户信息解密失败");
            }
            OAuth2UserInfo userInfo = objectMapper.readValue(userJson, OAuth2UserInfo.class);
            if (!StringUtils.hasText(userInfo.getLoginName())) {
                throw new BusinessException(401, "OAuth2 用户 loginName 为空");
            }
            return userInfo;
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("OAuth2 user info fetch failed", e);
            throw new BusinessException(401, "获取 OAuth2 用户信息失败");
        }
    }

    private static String randomStatus(int length) {
        StringBuilder sb = new StringBuilder(length);
        ThreadLocalRandom random = ThreadLocalRandom.current();
        for (int i = 0; i < length; i++) {
            sb.append(RANDOM_CHARS.charAt(random.nextInt(RANDOM_CHARS.length())));
        }
        return sb.toString();
    }
}
