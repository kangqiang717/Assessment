package com.assessment.service;

import com.assessment.util.CurrentUserRoles;
import com.assessment.dto.DashboardStatsVO;
import org.springframework.stereotype.Service;

@Service
public class DashboardService {

    private final DashboardStatsCacheService dashboardStatsCacheService;
    private final DashboardStatsComputeService dashboardStatsComputeService;

    public DashboardService(DashboardStatsCacheService dashboardStatsCacheService,
                            DashboardStatsComputeService dashboardStatsComputeService) {
        this.dashboardStatsCacheService = dashboardStatsCacheService;
        this.dashboardStatsComputeService = dashboardStatsComputeService;
    }

    public DashboardStatsVO stats(String welcomeName) {
        String roleType = CurrentUserRoles.isPlatformAdmin() ? "PLATFORM" : "DEPT";
        DashboardStatsVO cached = dashboardStatsCacheService.getCached(roleType);
        DashboardStatsVO vo;
        if (cached != null) {
            vo = cached;
        } else if ("PLATFORM".equals(roleType)) {
            vo = dashboardStatsComputeService.computePlatformStats();
        } else {
            vo = dashboardStatsComputeService.computeDeptStats();
        }
        vo.setWelcomeName(welcomeName != null ? welcomeName : "用户");
        return vo;
    }
}
