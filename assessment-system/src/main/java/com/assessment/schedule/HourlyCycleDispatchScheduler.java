package com.assessment.schedule;

import com.assessment.service.AssessTaskDispatchService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.LocalDate;

/**
 * 小时/天等周期任务需整点推送，不能仅依赖每日 00:00 的 PERIOD_TASK_SYNC。
 */
@Component
public class HourlyCycleDispatchScheduler {

    private static final Logger log = LoggerFactory.getLogger(HourlyCycleDispatchScheduler.class);

    private final AssessTaskDispatchService assessTaskDispatchService;

    public HourlyCycleDispatchScheduler(AssessTaskDispatchService assessTaskDispatchService) {
        this.assessTaskDispatchService = assessTaskDispatchService;
    }

    @Scheduled(cron = "0 0 * * * ?")
    public void dispatchOnHour() {
        try {
            int created = assessTaskDispatchService.dispatchCycleInstances(LocalDate.now());
            if (created > 0) {
                log.info("整点周期任务下发完成，新建 {} 条", created);
            }
        } catch (Exception e) {
            log.error("整点周期任务下发失败", e);
        }
    }
}
