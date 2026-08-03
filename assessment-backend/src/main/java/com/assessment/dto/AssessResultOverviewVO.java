package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
public class AssessResultOverviewVO {

    private Long periodId;
    private String taskCode;
    private String taskName;
    private String periodType;
    private String periodTypeName;
    private String assessCategory;
    private String assessCategoryName;
    private LocalDate startDate;
    private LocalDate endDate;
    private String periodStatus;
    private String assessPhase;
    private String assessPhaseName;

    private Long targetUserId;
    private String targetUserName;
    private String loginName;
    private Long targetRoleId;
    private String targetRoleName;

    /** 未填报/草稿/已提交/已通过/已退回 */
    private String fillStatus;
    private String fillStatusName;
    private Long fillId;
    private BigDecimal totalScore;
    private LocalDateTime submittedAt;

    private Integer overdueDays;
    private Boolean filled;
}
