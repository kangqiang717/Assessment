package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.config.DynamicTaskScheduler;
import com.assessment.entity.SysScheduledTask;
import com.assessment.mapper.SysScheduledTaskMapper;
import com.assessment.schedule.ScheduledTaskHandler;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class ScheduledTaskExecutorService {

    private final SysScheduledTaskMapper sysScheduledTaskMapper;
    private final DynamicTaskScheduler dynamicTaskScheduler;
    private final Map<String, ScheduledTaskHandler> handlerMap = new HashMap<>();

    public ScheduledTaskExecutorService(SysScheduledTaskMapper sysScheduledTaskMapper,
                                        DynamicTaskScheduler dynamicTaskScheduler,
                                        List<ScheduledTaskHandler> handlers) {
        this.sysScheduledTaskMapper = sysScheduledTaskMapper;
        this.dynamicTaskScheduler = dynamicTaskScheduler;
        for (ScheduledTaskHandler handler : handlers) {
            handlerMap.put(handler.taskCode(), handler);
        }
    }

    public void runTask(Long taskId, boolean manual) {
        SysScheduledTask task = getById(taskId);
        if (!manual && (task.getStatus() == null || task.getStatus() == 0)) {
            return;
        }
        ScheduledTaskHandler handler = handlerMap.get(task.getTaskCode());
        if (handler == null) {
            recordRun(taskId, "FAILED", "未找到任务处理器: " + task.getTaskCode(), 0L);
            throw new BusinessException("未找到任务处理器");
        }
        long start = System.currentTimeMillis();
        try {
            String message = handler.execute();
            recordRun(taskId, "SUCCESS", message, System.currentTimeMillis() - start);
        } catch (Exception e) {
            recordRun(taskId, "FAILED", e.getMessage(), System.currentTimeMillis() - start);
            if (manual) {
                throw new BusinessException("任务执行失败: " + e.getMessage());
            }
        }
    }

    private void recordRun(Long taskId, String status, String message, long durationMs) {
        SysScheduledTask update = new SysScheduledTask();
        update.setId(taskId);
        update.setLastRunAt(LocalDateTime.now());
        update.setLastRunStatus(status);
        update.setLastRunMessage(truncate(message, 500));
        update.setLastDurationMs(durationMs);
        sysScheduledTaskMapper.updateById(update);
    }

    public SysScheduledTask getById(Long id) {
        SysScheduledTask task = sysScheduledTaskMapper.selectById(id);
        if (task == null) {
            throw new BusinessException("定时任务不存在");
        }
        return task;
    }

    private static String truncate(String message, int max) {
        if (message == null) {
            return "";
        }
        return message.length() <= max ? message : message.substring(0, max);
    }
}
