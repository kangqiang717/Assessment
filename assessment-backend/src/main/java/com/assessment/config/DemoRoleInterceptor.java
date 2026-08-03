package com.assessment.config;

import com.assessment.common.DemoRoleContext;
import com.assessment.util.CurrentUserRoles;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@Component
public class DemoRoleInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        String role = CurrentUserRoles.isPlatformAdmin()
                ? DemoRoleContext.ROLE_PLATFORM_ADMIN
                : DemoRoleContext.ROLE_DEPT_ADMIN;
        DemoRoleContext.setRole(role);
        return true;
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response,
                                Object handler, Exception ex) {
        DemoRoleContext.clear();
    }
}
