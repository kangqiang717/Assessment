package com.assessment.config;

import com.assessment.entity.SysScheduledTask;
import com.assessment.util.TaskTimeUtil;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.scheduling.support.CronTrigger;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ScheduledFuture;
import java.util.function.LongConsumer;

@Component
public class DynamicTaskScheduler {

    private final ThreadPoolTaskScheduler taskScheduler;
    private final Map<Long, ScheduledFuture<?>> futures = new ConcurrentHashMap<>();

    public DynamicTaskScheduler(ThreadPoolTaskScheduler taskScheduler) {
        this.taskScheduler = taskScheduler;
    }

    public synchronized void reload(List<SysScheduledTask> tasks, LongConsumer runner) {
        futures.values().forEach(f -> f.cancel(false));
        futures.clear();
        for (SysScheduledTask task : tasks) {
            if (task.getStatus() != null && task.getStatus() == 1) {
                schedule(task, runner);
            }
        }
    }

    private void schedule(SysScheduledTask task, LongConsumer runner) {
        CronTrigger trigger = new CronTrigger(TaskTimeUtil.toCron(task.getExecuteTime()));
        ScheduledFuture<?> future = taskScheduler.schedule(() -> runner.accept(task.getId()), trigger);
        futures.put(task.getId(), future);
    }
}
