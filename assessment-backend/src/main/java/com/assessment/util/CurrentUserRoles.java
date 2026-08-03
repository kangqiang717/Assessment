package com.assessment.util;

import com.assessment.security.LoginUser;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.Collections;
import java.util.List;

public final class CurrentUserRoles {

    private CurrentUserRoles() {
    }

    public static List<String> getRoleCodes() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof LoginUser) {
            return ((LoginUser) auth.getPrincipal()).getRoleCodes();
        }
        return Collections.emptyList();
    }

    public static boolean hasRole(String roleCode) {
        return getRoleCodes().contains(roleCode);
    }

    public static boolean isPlatformAdmin() {
        return hasRole("PLATFORM_ADMIN") || hasRole("SYSTEM_ADMIN");
    }

    public static boolean isDeptAdmin() {
        return hasRole("DEPT_ADMIN");
    }
}
