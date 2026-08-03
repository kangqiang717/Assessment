package com.assessment.service;

import com.assessment.config.DynamicTaskScheduler;
import com.assessment.entity.SysScheduledTask;
import com.assessment.mapper.SysScheduledTaskMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import com.assessment.util.TaskTimeUtil;
import org.springframework.util.StringUtils;

import javax.annotation.PostConstruct;
import java.util.List;

@Service
public class SysScheduledTaskService {

    private final SysScheduledTaskMapper sysScheduledTaskMapper;
    private final DynamicTaskScheduler dynamicTaskScheduler;
    private final ScheduledTaskExecutorService scheduledTaskExecutorService;

    public SysScheduledTaskService(SysScheduledTaskMapper sysScheduledTaskMapper,
                                   DynamicTaskScheduler dynamicTaskScheduler,
                                   ScheduledTaskExecutorService scheduledTaskExecutorService) {
        this.sysScheduledTaskMapper = sysScheduledTaskMapper;
        this.dynamicTaskScheduler = dynamicTaskScheduler;
        this.scheduledTaskExecutorService = scheduledTaskExecutorService;
    }

    @PostConstruct
    public void initScheduler() {
        reloadScheduler();
    }

    public List<SysScheduledTask> listAll() {
        return sysScheduledTaskMapper.selectList(new LambdaQueryWrapper<SysScheduledTask>()
                .orderByAsc(SysScheduledTask::getSortOrder)
                .orderByAsc(SysScheduledTask::getId));
    }

    public SysScheduledTask getById(Long id) {
        return scheduledTaskExecutorService.getById(id);
    }

    public SysScheduledTask updateConfig(Long id, String executeTime, Integer status) {
        SysScheduledTask task = getById(id);
        if (StringUtils.hasText(executeTime)) {
            TaskTimeUtil.validateTime(executeTime);
            task.setExecuteTime(TaskTimeUtil.normalizeTime(executeTime));
        }
        if (status != null) {
            task.setStatus(status);
        }
        sysScheduledTaskMapper.updateById(task);
        reloadScheduler();
        return getById(id);
    }

    public SysScheduledTask enable(Long id) {
        return updateConfig(id, null, 1);
    }

    public SysScheduledTask disable(Long id) {
        return updateConfig(id, null, 0);
    }

    public void runNow(Long id) {
        scheduledTaskExecutorService.runTask(id, true);
    }

    public void reloadScheduler() {
        dynamicTaskScheduler.reload(listAll(), taskId -> scheduledTaskExecutorService.runTask(taskId, false));
    }

}
