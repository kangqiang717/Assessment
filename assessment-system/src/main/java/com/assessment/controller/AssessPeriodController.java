package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.service.AssessPeriodService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/periods")
public class AssessPeriodController {

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessPeriodService assessPeriodService;

    public AssessPeriodController(AssessPeriodMapper assessPeriodMapper,
                                  AssessPeriodService assessPeriodService) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessPeriodService = assessPeriodService;
    }

    @GetMapping
    public Result<Page<AssessPeriod>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String periodType,
            @RequestParam(required = false) Integer isTemplate,
            @RequestParam(required = false) String status) {
        LambdaQueryWrapper<AssessPeriod> qw = new LambdaQueryWrapper<AssessPeriod>()
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId);
        if (StringUtils.hasText(periodType)) {
            qw.eq(AssessPeriod::getPeriodType, periodType);
        }
        if (isTemplate != null) {
            qw.eq(AssessPeriod::getIsTemplate, isTemplate);
        }
        if (StringUtils.hasText(status)) {
            qw.eq(AssessPeriod::getStatus, status);
        }
        return Result.ok(assessPeriodMapper.selectPage(new Page<AssessPeriod>(page, size), qw));
    }

    /** 考核任务等下拉：考核周期模块中已启用的配置（非任务实例） */
    @GetMapping("/options")
    public Result<List<AssessPeriod>> options() {
        List<AssessPeriod> list = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getStatus, "ACTIVE")
                        .eq(AssessPeriod::getIsTemplate, 1)
                        .orderByDesc(AssessPeriod::getStartDate)
                        .orderByDesc(AssessPeriod::getId));
        return Result.ok(list);
    }

    @GetMapping("/{id:\\d+}")
    public Result<AssessPeriod> get(@PathVariable Long id) {
        return Result.ok(assessPeriodService.getById(id));
    }

    @PostMapping
    public Result<AssessPeriod> create(@RequestBody AssessPeriod period) {
        normalizeTemplatePeriod(period);
        return Result.ok(assessPeriodService.create(period));
    }

    @PutMapping("/{id:\\d+}")
    public Result<AssessPeriod> update(@PathVariable Long id, @RequestBody AssessPeriod period) {
        normalizeTemplatePeriod(period);
        return Result.ok(assessPeriodService.update(id, period));
    }

    @DeleteMapping("/{id:\\d+}")
    public Result<Void> delete(@PathVariable Long id) {
        assessPeriodService.delete(id);
        return Result.ok();
    }

    /** 考核周期模块仅维护 Cron 模板，统一按模板校验（不要求起止日期） */
    private void normalizeTemplatePeriod(AssessPeriod period) {
        period.setIsTemplate(1);
    }
}
