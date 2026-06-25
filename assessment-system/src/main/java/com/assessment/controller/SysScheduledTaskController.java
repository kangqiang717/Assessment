package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.SysScheduledTask;
import com.assessment.service.SysScheduledTaskService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/system/scheduled-tasks")
public class SysScheduledTaskController {

    private final SysScheduledTaskService sysScheduledTaskService;

    public SysScheduledTaskController(SysScheduledTaskService sysScheduledTaskService) {
        this.sysScheduledTaskService = sysScheduledTaskService;
    }

    @GetMapping
    public Result<List<SysScheduledTask>> list() {
        return Result.ok(sysScheduledTaskService.listAll());
    }

    @GetMapping("/{id}")
    public Result<SysScheduledTask> get(@PathVariable Long id) {
        return Result.ok(sysScheduledTaskService.getById(id));
    }

    @PutMapping("/{id}")
    public Result<SysScheduledTask> update(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String executeTime = body.get("executeTime") != null ? String.valueOf(body.get("executeTime")) : null;
        Integer status = body.get("status") != null ? Integer.valueOf(String.valueOf(body.get("status"))) : null;
        return Result.ok(sysScheduledTaskService.updateConfig(id, executeTime, status));
    }

    @PostMapping("/{id}/enable")
    public Result<SysScheduledTask> enable(@PathVariable Long id) {
        return Result.ok(sysScheduledTaskService.enable(id));
    }

    @PostMapping("/{id}/disable")
    public Result<SysScheduledTask> disable(@PathVariable Long id) {
        return Result.ok(sysScheduledTaskService.disable(id));
    }

    @PostMapping("/{id}/run")
    public Result<Void> runNow(@PathVariable Long id) {
        sysScheduledTaskService.runNow(id);
        return Result.ok();
    }

    @PostMapping("/reload")
    public Result<Void> reload() {
        sysScheduledTaskService.reloadScheduler();
        return Result.ok();
    }
}
