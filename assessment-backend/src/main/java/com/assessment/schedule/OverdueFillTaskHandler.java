package com.assessment.schedule;

import com.assessment.service.OverdueFillCheckService;
import org.springframework.stereotype.Component;

@Component
public class OverdueFillTaskHandler implements ScheduledTaskHandler {

    private final OverdueFillCheckService overdueFillCheckService;

    public OverdueFillTaskHandler(OverdueFillCheckService overdueFillCheckService) {
        this.overdueFillCheckService = overdueFillCheckService;
    }

    @Override
    public String taskCode() {
        return "OVERDUE_FILL_CHECK";
    }

    @Override
    public String execute() {
        return overdueFillCheckService.checkOverdueFills();
    }
}
