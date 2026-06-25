package com.assessment.service;

import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessPeriodMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.List;

@Service
public class PeriodTaskSyncService {

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessPeriodService assessPeriodService;
    private final AssessTaskDispatchService assessTaskDispatchService;

    public PeriodTaskSyncService(AssessPeriodMapper assessPeriodMapper,
                                 AssessPeriodService assessPeriodService,
                                 AssessTaskDispatchService assessTaskDispatchService) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessPeriodService = assessPeriodService;
        this.assessTaskDispatchService = assessTaskDispatchService;
    }

    @Transactional
    public String syncPeriodTasks() {
        LocalDate today = LocalDate.now();
        int statusUpdated = 0;
        int instanceCreated = 0;

        List<AssessPeriod> instances = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>().eq(AssessPeriod::getIsTemplate, 0));
        for (AssessPeriod period : instances) {
            String newStatus = resolveStatus(period, today);
            if (!newStatus.equals(period.getStatus())) {
                period.setStatus(newStatus);
                assessPeriodMapper.updateById(period);
                statusUpdated++;
            }
        }

        List<AssessPeriod> templates = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getIsTemplate, 1)
                        .eq(AssessPeriod::getStatus, "ACTIVE"));
        for (AssessPeriod template : templates) {
            if (!shouldGenerateToday(template, today)) {
                continue;
            }
            if (existsInstanceForToday(template, today)) {
                continue;
            }
            createInstanceFromTemplate(template, today);
            instanceCreated++;
        }

        return "同步完成：更新实例状态 " + statusUpdated + " 条，新建考核实例 " + instanceCreated
                + " 条，周期推送任务 " + assessTaskDispatchService.dispatchCycleInstances(today) + " 条";
    }

    private boolean existsInstanceForToday(AssessPeriod template, LocalDate today) {
        return assessPeriodMapper.selectCount(new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .eq(AssessPeriod::getCycleTemplateId, template.getId())
                .eq(AssessPeriod::getStartDate, today)) > 0;
    }

    private void createInstanceFromTemplate(AssessPeriod template, LocalDate today) {
        AssessPeriod instance = new AssessPeriod();
        instance.setPeriodName(template.getPeriodName() + "-" + today);
        instance.setPeriodType(template.getPeriodType());
        instance.setAssessCategory(template.getAssessCategory());
        instance.setCycleTemplateId(template.getId());
        instance.setCycleStartWeekday(template.getCycleStartWeekday());
        instance.setCycleStartDay(template.getCycleStartDay());
        instance.setCycleStartMonth(template.getCycleStartMonth());
        instance.setStartDate(today);
        instance.setEndDate(calcEndDate(template, today));
        instance.setStatus("ACTIVE");
        instance.setIsTemplate(0);
        instance.setRemark("定时任务自动生成");
        assessPeriodService.create(instance);
    }

    private LocalDate calcEndDate(AssessPeriod template, LocalDate start) {
        String type = template.getPeriodType();
        if ("WEEK".equals(type)) {
            return start.plusDays(6);
        }
        if ("MONTH".equals(type)) {
            return start.with(TemporalAdjusters.lastDayOfMonth());
        }
        if ("QUARTER".equals(type)) {
            return start.plusMonths(3).minusDays(1);
        }
        if ("HALF_YEAR".equals(type)) {
            return start.plusMonths(6).minusDays(1);
        }
        if ("YEAR".equals(type)) {
            return start.plusYears(1).minusDays(1);
        }
        return template.getEndDate() != null ? template.getEndDate() : start.plusMonths(1);
    }

    private boolean shouldGenerateToday(AssessPeriod template, LocalDate today) {
        String type = template.getPeriodType();
        if ("WEEK".equals(type)) {
            int weekday = today.getDayOfWeek().getValue();
            return template.getCycleStartWeekday() != null && weekday == template.getCycleStartWeekday();
        }
        if ("MONTH".equals(type)) {
            int day = template.getCycleStartDay() != null ? template.getCycleStartDay() : 1;
            return today.getDayOfMonth() == day;
        }
        if ("QUARTER".equals(type) || "HALF_YEAR".equals(type) || "YEAR".equals(type)) {
            int month = template.getCycleStartMonth() != null ? template.getCycleStartMonth() : 1;
            int day = template.getCycleStartDay() != null ? template.getCycleStartDay() : 1;
            return today.getMonthValue() == month && today.getDayOfMonth() == day;
        }
        return false;
    }

    private String resolveStatus(AssessPeriod period, LocalDate today) {
        if ("PENDING".equals(period.getStatus())) {
            return "PENDING";
        }
        if ("PAUSED".equals(period.getStatus())) {
            return "PAUSED";
        }
        if ("CLOSED".equals(period.getStatus())) {
            return period.getStatus();
        }
        if (period.getEndDate() != null && today.isAfter(period.getEndDate())) {
            return "CLOSED";
        }
        if (period.getStartDate() != null && today.isBefore(period.getStartDate())) {
            return "DRAFT";
        }
        return "ACTIVE";
    }
}
