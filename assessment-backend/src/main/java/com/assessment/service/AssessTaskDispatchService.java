package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.AssessSubject;
import com.assessment.entity.AssessTask;
import com.assessment.entity.SysUser;
import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.mapper.AssessSubjectMapper;
import com.assessment.mapper.AssessTaskMapper;
import com.assessment.mapper.SysUserMapper;
import com.assessment.util.AssessCodeUtil;
import com.assessment.util.CurrentUserRoles;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 平台管理员：根据考核周期实例向各主体/用户下发填报任务（assess_task）。
 */
@Service
public class AssessTaskDispatchService {

    private static final Long DEMO_PLATFORM_USER = 2L;

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessSubjectMapper assessSubjectMapper;
    private final AssessTaskMapper assessTaskMapper;
    private final AssessPeriodScopeService assessPeriodScopeService;
    private final AssessFillManageService assessFillManageService;
    private final SysUserMapper sysUserMapper;

    public AssessTaskDispatchService(AssessPeriodMapper assessPeriodMapper,
                                     AssessSubjectMapper assessSubjectMapper,
                                     AssessTaskMapper assessTaskMapper,
                                     AssessPeriodScopeService assessPeriodScopeService,
                                     AssessFillManageService assessFillManageService,
                                     SysUserMapper sysUserMapper) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessSubjectMapper = assessSubjectMapper;
        this.assessTaskMapper = assessTaskMapper;
        this.assessPeriodScopeService = assessPeriodScopeService;
        this.assessFillManageService = assessFillManageService;
        this.sysUserMapper = sysUserMapper;
    }

    @Transactional
    public int dispatch(Long periodId) {
        if (!CurrentUserRoles.isPlatformAdmin()) {
            throw new BusinessException("仅平台管理员可下发考核任务");
        }
        return dispatchInternal(periodId, LocalDate.now());
    }

    /** 考核任务开启时自动下发（无需平台管理员角色校验） */
    @Transactional
    public int dispatchOnStart(Long periodId) {
        return dispatchInternal(periodId, LocalDate.now());
    }

    /** 按考核周期类型定时推送新周期任务（由定时任务调用） */
    @Transactional
    public int dispatchCycleInstances(LocalDate today) {
        List<AssessPeriod> periods = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getIsTemplate, 0)
                        .eq(AssessPeriod::getStatus, "ACTIVE"));
        int total = 0;
        for (AssessPeriod period : periods) {
            if (!supportsCyclePush(period.getPeriodType())) {
                continue;
            }
            if (!isCycleStartDay(period, today)) {
                continue;
            }
            if (hasCycleTasks(period.getId(), period.getPeriodType(), today)) {
                continue;
            }
            total += dispatchInternal(period.getId(), today);
        }
        return total;
    }

    private int dispatchInternal(Long periodId, LocalDate cycleDate) {
        AssessPeriod period = assessPeriodMapper.selectById(periodId);
        if (period == null || (period.getIsTemplate() != null && period.getIsTemplate() == 1)) {
            throw new BusinessException("请选择有效的考核任务（周期实例）");
        }
        LocalDateTime cycleDateTime = resolveCycleDateTime(period, cycleDate);
        List<Long> targetUserIds = assessPeriodScopeService.listTargetUserIds(periodId);
        if (!targetUserIds.isEmpty()) {
            return dispatchToUsers(period, targetUserIds, cycleDateTime);
        }
        List<Long> subjectIds = assessPeriodScopeService.listSubjectIds(periodId);
        if (subjectIds.isEmpty()) {
            throw new BusinessException("请先在「配置」中选择考核对象");
        }
        return dispatchToSubjects(period, subjectIds, cycleDateTime);
    }

    private int dispatchToUsers(AssessPeriod period, List<Long> targetUserIds, LocalDateTime cycleDateTime) {
        String evalType = evalTypeFromCategory(period.getAssessCategory());
        LocalDate cycleDate = cycleDateTime.toLocalDate();
        LocalDate due = period.getEndDate() != null ? period.getEndDate() : cycleDate.plusMonths(1);
        String cycleKey = AssessCodeUtil.cycleKey(period.getPeriodType(), cycleDateTime, period.getId(), assessTaskMapper);
        int created = 0;
        for (Long userId : targetUserIds) {
            String code = buildTaskCode(period.getPeriodCode(), cycleKey, userId, period.getPeriodType());
            if (existsTask(period.getId(), code, userId)) {
                continue;
            }
            AssessTask task = new AssessTask();
            task.setTaskCode(code);
            task.setPeriodId(period.getId());
            task.setEvalType(evalType);
            task.setSubjectId(resolveSubjectIdForUser(userId));
            task.setAssigneeId(userId);
            task.setTaskStatus("PENDING");
            task.setDueDate(due);
            task.setCreatedBy(DEMO_PLATFORM_USER);
            task.setRemark("考核下发：" + period.getPeriodName());
            assessTaskMapper.insert(task);
            assessFillManageService.autoCreateFillFromTask(task);
            created++;
        }
        return created;
    }

    private int dispatchToSubjects(AssessPeriod period, List<Long> subjectIds, LocalDateTime cycleDateTime) {
        List<AssessSubject> subjects = assessSubjectMapper.selectBatchIds(subjectIds);
        int created = 0;
        LocalDate cycleDate = cycleDateTime.toLocalDate();
        LocalDate due = period.getEndDate() != null ? period.getEndDate() : cycleDate.plusMonths(1);
        String cycleKey = AssessCodeUtil.cycleKey(period.getPeriodType(), cycleDateTime, period.getId(), assessTaskMapper);
        for (AssessSubject subject : subjects) {
            if (subject == null) {
                continue;
            }
            for (String evalType : evalTypesFor(subject.getSubjectType())) {
                String code = "TASK_" + period.getPeriodCode() + "_" + cycleKey + "_" + evalType + "_" + subject.getId();
                if (assessTaskMapper.selectCount(new LambdaQueryWrapper<AssessTask>()
                        .eq(AssessTask::getPeriodId, period.getId())
                        .eq(AssessTask::getTaskCode, code)) > 0) {
                    continue;
                }
                List<Long> assignees = assessPeriodScopeService.listTargetUserIds(period.getId());
                Long assigneeId = assignees.isEmpty() ? null : assignees.get(0);
                AssessTask task = new AssessTask();
                task.setTaskCode(code);
                task.setPeriodId(period.getId());
                task.setEvalType(evalType);
                task.setSubjectId(subject.getId());
                task.setAssigneeId(assigneeId);
                task.setTaskStatus("PENDING");
                task.setDueDate(due);
                task.setCreatedBy(DEMO_PLATFORM_USER);
                task.setRemark("平台下发：" + period.getPeriodName());
                assessTaskMapper.insert(task);
                if (assigneeId != null) {
                    assessFillManageService.autoCreateFillFromTask(task);
                }
                created++;
            }
        }
        return created;
    }

    private String buildTaskCode(String periodCode, String cycleKey, Long userId, String periodType) {
        if (AssessCodeUtil.usesDynamicCycleTaskCode(periodType) && StringUtils.hasText(cycleKey)) {
            String base = AssessCodeUtil.stripPeriodSuffix(periodCode, periodType);
            return base + cycleKey + "_U" + userId;
        }
        return periodCode + "_U" + userId;
    }

    private boolean existsTask(Long periodId, String taskCode, Long assigneeId) {
        return assessTaskMapper.selectCount(new LambdaQueryWrapper<AssessTask>()
                .eq(AssessTask::getPeriodId, periodId)
                .eq(AssessTask::getTaskCode, taskCode)
                .eq(AssessTask::getAssigneeId, assigneeId)) > 0;
    }

    private boolean hasCycleTasks(Long periodId, String periodType, LocalDate today) {
        if ("ONE_TIME".equals(periodType)) {
            return assessTaskMapper.selectCount(new LambdaQueryWrapper<AssessTask>()
                    .eq(AssessTask::getPeriodId, periodId)) > 0;
        }
        LocalDateTime start = today.atStartOfDay();
        LocalDateTime end = start.plusDays(1);
        if ("HOUR".equals(periodType)) {
            LocalDateTime now = LocalDateTime.now();
            start = now.withMinute(0).withSecond(0).withNano(0);
            end = start.plusHours(1);
        }
        return assessTaskMapper.selectCount(new LambdaQueryWrapper<AssessTask>()
                .eq(AssessTask::getPeriodId, periodId)
                .ge(AssessTask::getCreatedAt, start)
                .lt(AssessTask::getCreatedAt, end)) > 0;
    }

    private boolean supportsCyclePush(String periodType) {
        return "WEEK".equals(periodType) || "MONTH".equals(periodType)
                || "QUARTER".equals(periodType) || "HALF_YEAR".equals(periodType)
                || "YEAR".equals(periodType) || "DAY".equals(periodType)
                || "HOUR".equals(periodType) || "HALF_MONTH".equals(periodType)
                || "ONE_TIME".equals(periodType);
    }

    private boolean isCycleStartDay(AssessPeriod period, LocalDate today) {
        AssessPeriod template = resolveTemplate(period);
        String type = period.getPeriodType();
        if ("DAY".equals(type) || "HOUR".equals(type) || "ONE_TIME".equals(type)) {
            return true;
        }
        if ("HALF_MONTH".equals(type)) {
            int day = today.getDayOfMonth();
            return day == 1 || day == 16;
        }
        if ("WEEK".equals(type)) {
            int weekday = template != null && template.getCycleStartWeekday() != null
                    ? template.getCycleStartWeekday() : 1;
            return today.getDayOfWeek().getValue() == weekday;
        }
        if ("MONTH".equals(type)) {
            int day = template != null && template.getCycleStartDay() != null
                    ? template.getCycleStartDay() : 1;
            return today.getDayOfMonth() == day;
        }
        if ("QUARTER".equals(type) || "HALF_YEAR".equals(type) || "YEAR".equals(type)) {
            int month = template != null && template.getCycleStartMonth() != null
                    ? template.getCycleStartMonth() : 1;
            int day = template != null && template.getCycleStartDay() != null
                    ? template.getCycleStartDay() : 1;
            return today.getMonthValue() == month && today.getDayOfMonth() == day;
        }
        return false;
    }

    private AssessPeriod resolveTemplate(AssessPeriod period) {
        if (period.getCycleTemplateId() == null) {
            return null;
        }
        return assessPeriodMapper.selectById(period.getCycleTemplateId());
    }

    private Long resolveSubjectIdForUser(Long userId) {
        SysUser user = sysUserMapper.selectById(userId);
        if (user != null && user.getOrgId() != null) {
            return user.getOrgId();
        }
        return userId;
    }

    private String evalTypeFromCategory(String category) {
        if ("REGION".equals(category)) {
            return "REGION";
        }
        if ("POST".equals(category)) {
            return "POST";
        }
        return "DEPT_COMPOSITE";
    }

    private LocalDateTime resolveCycleDateTime(AssessPeriod period, LocalDate cycleDate) {
        if ("HOUR".equals(period.getPeriodType())) {
            return LocalDateTime.now();
        }
        return cycleDate.atStartOfDay();
    }

    private List<String> evalTypesFor(String subjectType) {
        List<String> types = new ArrayList<>();
        if ("REGION".equals(subjectType)) {
            types.add("REGION");
        } else if ("DEPT".equals(subjectType)) {
            types.add("DEPT_SINGLE");
            types.add("DEPT_COMPOSITE");
        } else if ("POST".equals(subjectType)) {
            types.add("POST");
        } else {
            types.add("DEPT_COMPOSITE");
        }
        return types;
    }
}
