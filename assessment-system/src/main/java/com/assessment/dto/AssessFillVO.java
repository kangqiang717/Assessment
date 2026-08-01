package com.assessment.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class AssessFillVO {

    private Long id;
    private String fillCode;
    private Long taskId;
    private String taskCode;
    private Long periodId;
    private String periodName;
    private String periodType;
    private String periodTypeName;
    /** 评价方法：REGION/DEPT/POST */
    private String assessCategory;
    private LocalDate startDate;
    private LocalDate endDate;
    private String evalType;
    private Long subjectId;
    private String subjectName;
    /** 考核对象（填报人） */
    private String targetName;
    private String fillStatus;
    private BigDecimal totalScore;
    private Integer rankNo;
    private Long submitterId;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime submittedAt;
    private String remark;
    private String fillerName;
    private String fillerPhone;
    /** 是否已保存过草稿 */
    private Boolean draftSaved;
    /** 考核说明（来自考核任务） */
    private String description;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createdAt;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updatedAt;
    /** 审批记录最新时间（列表展示用） */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime recordUpdatedAt;
    private List<AssessFillDetailVO> details;
    private List<AssessAuditVO> auditHistory;
}
