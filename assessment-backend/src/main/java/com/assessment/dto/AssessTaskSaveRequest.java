package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
public class AssessTaskSaveRequest {

    private Long id;
    private String taskCode;
    private String taskName;
    /** 周期模板ID（is_template=1） */
    private Long cycleTemplateId;
    private String periodType;
    /** REGION/DEPT/POST */
    private String assessCategory;
    private LocalDate startDate;
    private LocalDate endDate;
    private String description;
    private String status;
    /** INDICATOR / CUSTOM */
    private String contentMode;
    private BigDecimal totalScore;
    /** 是否允许上传附件：0否 1是 */
    private Integer allowAttachment;
    private List<AssessPeriodItemDTO> items;
}
