package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class AssessPeriodItemDTO {

    private Long id;
    private String itemType;
    private Long l1Id;
    private Long l2Id;
    private String indicatorCode;
    private String indicatorName;
    private String dataSourceType;
    private Long datasourceId;
    private String dbCatalog;
    private String dbSchema;
    private String dbTableName;
    private String querySql;
    private String assessContent;
    private String evaluationStandard;
    private String customContent;
    private String scoringStandard;
    private BigDecimal scoreWeight;
    private BigDecimal scoreRatio;
    private Integer allowAttachment;
    private Integer sortOrder;
}
