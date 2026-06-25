package com.assessment.util;

import com.assessment.entity.AssessPeriod;

import java.time.LocalDate;

public final class AssessPhaseUtil {

    private AssessPhaseUtil() {
    }

    public static String resolvePhase(AssessPeriod period) {
        if (period == null) {
            return null;
        }
        if ("PENDING".equals(period.getStatus())) {
            return "NOT_DISPATCHED";
        }
        if ("PAUSED".equals(period.getStatus())) {
            return "PAUSED";
        }
        LocalDate today = LocalDate.now();
        if ("CLOSED".equals(period.getStatus()) || (period.getEndDate() != null && today.isAfter(period.getEndDate()))) {
            return "FINISHED";
        }
        if (period.getStartDate() != null && today.isBefore(period.getStartDate())) {
            return "NOT_STARTED";
        }
        return "IN_PROGRESS";
    }

    public static String phaseName(String phase) {
        if (phase == null) {
            return "-";
        }
        switch (phase) {
            case "NOT_DISPATCHED":
                return "未下发";
            case "NOT_STARTED":
                return "已下发，未开始";
            case "IN_PROGRESS":
                return "考核中";
            case "AUDITING":
                return "审核中";
            case "FINISHED":
                return "考核结束";
            case "PAUSED":
                return "考核暂停";
            default:
                return phase;
        }
    }

    public static String statusName(String status) {
        if (status == null) {
            return "-";
        }
        switch (status) {
            case "PENDING":
                return "待开启";
            case "ACTIVE":
                return "运行中";
            case "PAUSED":
                return "暂停";
            case "CLOSED":
                return "结束";
            default:
                return status;
        }
    }
}
