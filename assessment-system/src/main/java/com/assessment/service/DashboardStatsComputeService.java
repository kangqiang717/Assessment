package com.assessment.service;

import com.assessment.dto.DashboardStatsVO;
import com.assessment.entity.AssessFill;
import com.assessment.entity.AssessNotice;
import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessFillMapper;
import com.assessment.mapper.AssessNoticeMapper;
import com.assessment.mapper.AssessPeriodMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class DashboardStatsComputeService {

    private static final Long DEMO_DEPT_USER_ID = 3L;
    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessFillMapper assessFillMapper;
    private final AssessNoticeMapper assessNoticeMapper;

    public DashboardStatsComputeService(AssessPeriodMapper assessPeriodMapper,
                                        AssessFillMapper assessFillMapper,
                                        AssessNoticeMapper assessNoticeMapper) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessFillMapper = assessFillMapper;
        this.assessNoticeMapper = assessNoticeMapper;
    }

    public DashboardStatsVO computePlatformStats() {
        DashboardStatsVO vo = new DashboardStatsVO();
        vo.setRoleType("PLATFORM");
        fillPlatformStats(vo);
        return vo;
    }

    public DashboardStatsVO computeDeptStats() {
        DashboardStatsVO vo = new DashboardStatsVO();
        vo.setRoleType("DEPT");
        fillDeptStats(vo);
        return vo;
    }

    private void fillPlatformStats(DashboardStatsVO vo) {
        List<AssessPeriod> tasks = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getIsTemplate, 0)
                        .orderByDesc(AssessPeriod::getStartDate)
                        .last("LIMIT 200"));
        vo.setTaskTotal((long) tasks.size());

        Map<String, Long> phases = new LinkedHashMap<>();
        phases.put("NOT_STARTED", 0L);
        phases.put("IN_PROGRESS", 0L);
        phases.put("FINISHED", 0L);
        for (AssessPeriod t : tasks) {
            String phase = resolvePhase(t);
            phases.merge(phase, 1L, Long::sum);
        }
        vo.setTaskPhaseStats(phases);

        vo.setPendingAuditCount(countFills("SUBMITTED", null));
        vo.setSubmittedFillCount(countFills("SUBMITTED", null));
        vo.setApprovedFillCount(countFills("APPROVED", null));

        vo.setNoticeCount(assessNoticeMapper.selectCount(
                new LambdaQueryWrapper<AssessNotice>().eq(AssessNotice::getSendStatus, "SENT")));

        vo.setRecentTasks(tasks.stream().limit(6).map(t -> {
            DashboardStatsVO.DashboardTaskBrief b = new DashboardStatsVO.DashboardTaskBrief();
            b.setId(t.getId());
            b.setTaskCode(t.getPeriodCode());
            b.setTaskName(t.getPeriodName());
            b.setAssessPhaseName(phaseName(resolvePhase(t)));
            b.setStartDate(t.getStartDate() != null ? t.getStartDate().toString() : "");
            b.setEndDate(t.getEndDate() != null ? t.getEndDate().toString() : "");
            return b;
        }).collect(Collectors.toList()));
    }

    private void fillDeptStats(DashboardStatsVO vo) {
        List<AssessFill> mine = assessFillMapper.selectList(
                new LambdaQueryWrapper<AssessFill>()
                        .and(w -> w.eq(AssessFill::getCreatedBy, DEMO_DEPT_USER_ID)
                                .or().isNull(AssessFill::getCreatedBy))
                        .orderByDesc(AssessFill::getUpdatedAt));

        long draft = 0;
        long rejected = 0;
        long overdue = 0;
        LocalDate today = LocalDate.now();

        for (AssessFill f : mine) {
            if ("DRAFT".equals(f.getFillStatus())) {
                draft++;
                if (isOverdue(f, today)) {
                    overdue++;
                }
            } else if ("REJECTED".equals(f.getFillStatus())) {
                rejected++;
                if (isOverdue(f, today)) {
                    overdue++;
                }
            }
        }

        vo.setDraftFillCount(draft);
        vo.setRejectedFillCount(rejected);
        vo.setOverdueFillCount(overdue);
        vo.setPendingFillTotal(draft + rejected);
        vo.setDeptSubmittedCount(mine.stream().filter(f -> "SUBMITTED".equals(f.getFillStatus())).count());
        vo.setDeptApprovedCount(mine.stream().filter(f -> "APPROVED".equals(f.getFillStatus())).count());

        vo.setRecentPendingFills(mine.stream()
                .filter(f -> "DRAFT".equals(f.getFillStatus()) || "REJECTED".equals(f.getFillStatus()))
                .limit(8)
                .map(f -> toFillBrief(f, today))
                .collect(Collectors.toList()));
    }

    private DashboardStatsVO.DashboardFillBrief toFillBrief(AssessFill f, LocalDate today) {
        DashboardStatsVO.DashboardFillBrief b = new DashboardStatsVO.DashboardFillBrief();
        b.setId(f.getId());
        b.setFillCode(f.getFillCode());
        b.setFillStatus(f.getFillStatus());
        b.setFillStatusName(fillStatusName(f.getFillStatus(), isOverdue(f, today)));
        if (f.getPeriodId() != null) {
            AssessPeriod p = assessPeriodMapper.selectById(f.getPeriodId());
            if (p != null) {
                b.setTaskName(p.getPeriodName());
            }
        }
        if (f.getUpdatedAt() != null) {
            b.setUpdatedAt(f.getUpdatedAt().format(DT_FMT));
        }
        return b;
    }

    private String fillStatusName(String status, boolean overdue) {
        if ("DRAFT".equals(status)) {
            return overdue ? "超时未填报" : "未填报";
        }
        if ("REJECTED".equals(status)) {
            return overdue ? "超时待填报" : "驳回待填报";
        }
        return status;
    }

    private boolean isOverdue(AssessFill fill, LocalDate today) {
        if (fill.getPeriodId() == null) {
            return false;
        }
        AssessPeriod period = assessPeriodMapper.selectById(fill.getPeriodId());
        return period != null && period.getEndDate() != null && today.isAfter(period.getEndDate());
    }

    private long countFills(String status, Long createdBy) {
        LambdaQueryWrapper<AssessFill> qw = new LambdaQueryWrapper<AssessFill>()
                .eq(AssessFill::getFillStatus, status);
        if (createdBy != null) {
            qw.eq(AssessFill::getCreatedBy, createdBy);
        }
        return assessFillMapper.selectCount(qw);
    }

    private String resolvePhase(AssessPeriod period) {
        LocalDate today = LocalDate.now();
        if ("CLOSED".equals(period.getStatus())
                || (period.getEndDate() != null && today.isAfter(period.getEndDate()))) {
            return "FINISHED";
        }
        if (period.getStartDate() != null && today.isBefore(period.getStartDate())) {
            return "NOT_STARTED";
        }
        return "IN_PROGRESS";
    }

    private String phaseName(String phase) {
        if (phase == null) {
            return "-";
        }
        switch (phase) {
            case "NOT_STARTED":
                return "未开始";
            case "IN_PROGRESS":
                return "考核中";
            case "FINISHED":
                return "已结束";
            default:
                return phase;
        }
    }
}
