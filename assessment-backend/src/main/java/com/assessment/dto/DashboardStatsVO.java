package com.assessment.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Data
public class DashboardStatsVO {

    private String roleType;
    private String welcomeName;

    /** 平台管理员 */
    private Long taskTotal;
    private Map<String, Long> taskPhaseStats = new LinkedHashMap<>();
    private Long pendingAuditCount;
    private Long approvedFillCount;
    private Long submittedFillCount;
    private Long noticeCount;
    private List<DashboardTaskBrief> recentTasks = new ArrayList<>();

    /** 部门管理员 */
    private Long pendingFillTotal;
    private Long draftFillCount;
    private Long overdueFillCount;
    private Long rejectedFillCount;
    private Long deptSubmittedCount;
    private Long deptApprovedCount;
    private List<DashboardFillBrief> recentPendingFills = new ArrayList<>();

    @Data
    public static class DashboardTaskBrief {
        private Long id;
        private String taskCode;
        private String taskName;
        private String assessPhaseName;
        private String startDate;
        private String endDate;
    }

    @Data
    public static class DashboardFillBrief {
        private Long id;
        private String fillCode;
        private String taskName;
        private String fillStatus;
        private String fillStatusName;
        private String updatedAt;
    }
}
