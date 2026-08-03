package com.assessment.util;

import com.assessment.security.LoginUser;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class CurrentUserUtil {

    private CurrentUserUtil() {
    }

    public static Long getUserIdOrNull() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof LoginUser) {
            return ((LoginUser) auth.getPrincipal()).getUser().getId();
        }
        return null;
    }

    public static Long getUserIdOrDefault(Long defaultId) {
        Long id = getUserIdOrNull();
        return id != null ? id : defaultId;
    }
}
