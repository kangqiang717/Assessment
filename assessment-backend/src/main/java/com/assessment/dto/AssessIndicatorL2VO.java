package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class AssessIndicatorL2VO {

    private Long id;
    private Long l1Id;
    private String l1IndicatorName;
    private Long subjectId;
    private String subjectName;
    private String indicatorCode;
    private String versionNo;
    private String indicatorName;
    private BigDecimal score;
    private Integer sortOrder;
    private String reportTemplate;
    private String reportTemplateName;
    private Integer status;
    private String assessCriteria;
    private String scoringStandard;
    private String advancedTargetRef;
    private String provinceTargetRef;
    private String remark;
}
