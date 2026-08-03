package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
public class AssessTaskVO {

    private Long id;
    private String taskCode;
    private String taskName;
    private Long cycleTemplateId;
    private String cycleTemplateName;
    private String periodType;
    private String periodTypeName;
    private String assessCategory;
    private LocalDate startDate;
    private LocalDate endDate;
    private String assessPhase;
    private String assessPhaseName;
    private String description;
    private String status;
    private String statusName;
    private String contentMode;
    private BigDecimal totalScore;
    private Integer allowAttachment;
    private List<AssessPeriodItemDTO> items;
    private List<AssessPeriodAttachmentDTO> attachments;
    private List<String> scopeSubjectNames;
    private List<String> scopeTargetNames;
}
