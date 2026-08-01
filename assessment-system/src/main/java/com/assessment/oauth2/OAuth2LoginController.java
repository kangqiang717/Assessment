package com.assessment.oauth2;

import com.assessment.dto.LoginResponse;
import com.assessment.security.LoginUser;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.servlet.view.RedirectView;

import javax.servlet.http.HttpServletRequest;
import java.io.UnsupportedEncodingException;
import java.net.URI;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Controller
public class OAuth2LoginController {

    private final OAuth2Properties oauth2Properties;
    private final OAuth2ClientService oauth2ClientService;
    private final OAuth2UserSyncService oauth2UserSyncService;
    private final com.assessment.service.AuthService authService;

    public OAuth2LoginController(OAuth2Properties oauth2Properties,
                                 OAuth2ClientService oauth2ClientService,
                                 OAuth2UserSyncService oauth2UserSyncService,
                                 com.assessment.service.AuthService authService) {
        this.oauth2Properties = oauth2Properties;
        this.oauth2ClientService = oauth2ClientService;
        this.oauth2UserSyncService = oauth2UserSyncService;
        this.authService = authService;
    }

    @GetMapping("/login")
    public RedirectView login(HttpServletRequest request) throws UnsupportedEncodingException {
        if (!oauth2Properties.isEnabled()) {
            return new RedirectView(oauth2Properties.getFrontendLoginUrl() + "#/admin-login");
        }

        String code = request.getParameter("code");
        if (!StringUtils.hasText(code)) {
            String redirectUrl = request.getParameter("redirectUrl");
            String authUrl = oauth2ClientService.buildAuthorizationUrl(
                    StringUtils.hasText(redirectUrl) ? redirectUrl : oauth2Properties.getFrontendIndexUrl());
            return new RedirectView(authUrl);
        }

        String status = request.getParameter("status");
        String currentUrl = oauth2Properties.getCallbackUrl();
        OAuth2UserInfo userInfo = oauth2ClientService.handleCallback(code, status, currentUrl);
        LoginUser loginUser = oauth2UserSyncService.syncUser(userInfo);
        LoginResponse response = authService.buildLoginResponse(loginUser);

        String gotoUrl = request.getParameter("goto");
        String targetBase = StringUtils.hasText(gotoUrl) && !gotoUrl.equalsIgnoreCase(currentUrl)
                ? gotoUrl
                : oauth2Properties.getFrontendIndexUrl();

        String roles = response.getRoles() == null ? "" : String.join(",", response.getRoles());

        String redirect = targetBase
                + "?token=" + urlEncode(response.getToken())
                + "&userId=" + response.getUserId()
                + "&username=" + urlEncode(response.getUsername())
                + "&realName=" + urlEncode(response.getRealName() != null ? response.getRealName() : "")
                + "&roles=" + urlEncode(roles);
        return new RedirectView(redirect);
    }

    /**
     * 单点登出：跳转 IdP logout，完成后回跳到统一身份认证登录页（logout-goto-url）。
     * 使用 ResponseEntity 设置 Location，避免 RedirectView 再次编码破坏 goto 参数。
     */
    @GetMapping("/logout")
    public ResponseEntity<Void> logout() {
        if (!oauth2Properties.isEnabled()) {
            return ResponseEntity.status(HttpStatus.FOUND)
                    .location(URI.create(oauth2Properties.getFrontendLoginUrl() + "#/admin-login"))
                    .build();
        }
        String gotoUrl = resolveLogoutGotoUrl();
        String logoutUrl = oauth2ClientService.buildLogoutUrl(gotoUrl);
        return ResponseEntity.status(HttpStatus.FOUND)
                .location(URI.create(logoutUrl))
                .build();
    }

    /**
     * 登出后落地页：优先 logout-goto-url（统一身份认证登录页）。
     * 若指向 IdP /oauth2/login 且未带 client_id，自动补上，避免 IdP 落到门户空白首页。
     */
    private String resolveLogoutGotoUrl() {
        String gotoUrl = StringUtils.hasText(oauth2Properties.getLogoutGotoUrl())
                ? oauth2Properties.getLogoutGotoUrl().trim()
                : oauth2Properties.getFrontendLoginUrl();
        if (!StringUtils.hasText(gotoUrl)) {
            gotoUrl = oauth2Properties.getFrontendIndexUrl();
        }
        if (gotoUrl.contains("/zwmh/oauth2/login") && !gotoUrl.contains("client_id=")
                && StringUtils.hasText(oauth2Properties.getClientId())) {
            String sep = gotoUrl.contains("?") ? "&" : "?";
            gotoUrl = gotoUrl + sep + "client_id=" + oauth2Properties.getClientId();
        }
        return gotoUrl;
    }

    private static String urlEncode(String value) throws UnsupportedEncodingException {
        return URLEncoder.encode(value != null ? value : "", StandardCharsets.UTF_8.name());
    }
}
