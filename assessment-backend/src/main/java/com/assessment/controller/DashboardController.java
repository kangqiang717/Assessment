package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.DashboardStatsVO;
import com.assessment.security.LoginUser;
import com.assessment.service.DashboardService;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {

    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping("/stats")
    public Result<DashboardStatsVO> stats() {
        String name = "用户";
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof LoginUser) {
            LoginUser user = (LoginUser) auth.getPrincipal();
            if (user.getUser().getRealName() != null) {
                name = user.getUser().getRealName();
            } else {
                name = user.getUser().getUsername();
            }
        }
        return Result.ok(dashboardService.stats(name));
    }
}
