package com.assessment.portalsso;

import com.assessment.common.BusinessException;
import com.assessment.dto.LoginResponse;
import com.assessment.oauth2.OAuth2Properties;
import com.assessment.security.LoginUser;
import com.assessment.service.AuthService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.view.RedirectView;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Controller
public class PortalSsoController {

    private static final Logger log = LoggerFactory.getLogger(PortalSsoController.class);

    private final PortalSsoProperties portalSsoProperties;
    private final PortalSsoTicketService ticketService;
    private final PortalSsoUserSyncService userSyncService;
    private final AuthService authService;
    private final OAuth2Properties oauth2Properties;

    public PortalSsoController(PortalSsoProperties portalSsoProperties,
                               PortalSsoTicketService ticketService,
                               PortalSsoUserSyncService userSyncService,
                               AuthService authService,
                               OAuth2Properties oauth2Properties) {
        this.portalSsoProperties = portalSsoProperties;
        this.ticketService = ticketService;
        this.userSyncService = userSyncService;
        this.authService = authService;
        this.oauth2Properties = oauth2Properties;
    }

    /**
     * 统一门户带 ticket 进入：验票 → 同步用户 → 302 到前端 index?token=...#/dashboard
     */
    @GetMapping("/sso/portal")
    public RedirectView consume(@RequestParam("ticket") String ticket,
                                @RequestParam(value = "redirect", required = false) String redirect)
            throws UnsupportedEncodingException {
        if (!portalSsoProperties.isEnabled()) {
            return errorRedirect("门户票据 SSO 未启用");
        }
        try {
            PortalSsoTicketService.PortalSsoIdentity identity = ticketService.consume(ticket);
            LoginUser loginUser = userSyncService.syncUser(identity);
            LoginResponse response = authService.buildLoginResponse(loginUser);

            String landing = resolveLanding(redirect);
            String roles = response.getRoles() == null ? "" : String.join(",", response.getRoles());
            String query = "token=" + urlEncode(response.getToken())
                    + "&userId=" + response.getUserId()
                    + "&username=" + urlEncode(response.getUsername())
                    + "&realName=" + urlEncode(response.getRealName() != null ? response.getRealName() : "")
                    + "&roles=" + urlEncode(roles);
            String location = insertQueryBeforeHash(landing, query);
            log.info("Portal SSO success user={} -> {}", identity.getUsername(), landing);
            return new RedirectView(location);
        } catch (BusinessException e) {
            log.warn("Portal SSO failed: {}", e.getMessage());
            return errorRedirect(e.getMessage());
        } catch (Exception e) {
            log.error("Portal SSO error", e);
            return errorRedirect("门户单点登录失败");
        }
    }

    private String resolveLanding(String redirect) {
        if (StringUtils.hasText(redirect) && (redirect.startsWith("http://") || redirect.startsWith("https://"))) {
            return redirect;
        }
        String index = oauth2Properties.getFrontendIndexUrl();
        if (!StringUtils.hasText(index)) {
            index = "http://127.0.0.1:18081/assessment/index";
        }
        if (!index.contains("#")) {
            return index.endsWith("/") ? index + "#/dashboard" : index + "#/dashboard";
        }
        return index;
    }

    /** 保证 query 在 hash 之前：index?token=...#/dashboard */
    static String insertQueryBeforeHash(String url, String queryWithoutQuestion) {
        int hash = url.indexOf('#');
        if (hash < 0) {
            return url + (url.contains("?") ? "&" : "?") + queryWithoutQuestion;
        }
        String before = url.substring(0, hash);
        String hashPart = url.substring(hash);
        return before + (before.contains("?") ? "&" : "?") + queryWithoutQuestion + hashPart;
    }

    private RedirectView errorRedirect(String message) throws UnsupportedEncodingException {
        String login = oauth2Properties.getFrontendLoginUrl();
        if (!StringUtils.hasText(login)) {
            login = "http://127.0.0.1:18081/assessment/login";
        }
        String sep = login.contains("?") ? "&" : "?";
        return new RedirectView(login + sep + "ssoError=" + urlEncode(message == null ? "SSO失败" : message));
    }

    private String urlEncode(String value) throws UnsupportedEncodingException {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8.name());
    }
}
