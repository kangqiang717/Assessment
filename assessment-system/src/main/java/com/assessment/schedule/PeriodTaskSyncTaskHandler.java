package com.assessment.schedule;

import com.assessment.service.PeriodTaskSyncService;
import org.springframework.stereotype.Component;

@Component
public class PeriodTaskSyncTaskHandler implements ScheduledTaskHandler {

    private final PeriodTaskSyncService periodTaskSyncService;

    public PeriodTaskSyncTaskHandler(PeriodTaskSyncService periodTaskSyncService) {
        this.periodTaskSyncService = periodTaskSyncService;
    }

    @Override
    public String taskCode() {
        return "PERIOD_TASK_SYNC";
    }

    @Override
    public String execute() throws Exception {
        return periodTaskSyncService.syncPeriodTasks();
    }
}
