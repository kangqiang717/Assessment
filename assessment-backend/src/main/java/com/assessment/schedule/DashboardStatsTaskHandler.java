package com.assessment.schedule;

import com.assessment.service.DashboardStatsCacheService;
import org.springframework.stereotype.Component;

@Component
public class DashboardStatsTaskHandler implements ScheduledTaskHandler {

    private final DashboardStatsCacheService dashboardStatsCacheService;

    public DashboardStatsTaskHandler(DashboardStatsCacheService dashboardStatsCacheService) {
        this.dashboardStatsCacheService = dashboardStatsCacheService;
    }

    @Override
    public String taskCode() {
        return "DASHBOARD_STATS";
    }

    @Override
    public String execute() throws Exception {
        return dashboardStatsCacheService.refreshAll();
    }
}
