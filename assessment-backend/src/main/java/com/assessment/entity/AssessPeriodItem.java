package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("assess_period_item")
public class AssessPeriodItem {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long periodId;
    private String itemType;
    private Long l1Id;
    private Long l2Id;
    private String indicatorCode;
    private String indicatorName;
    /** MANUAL / SYSTEM */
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
    /** 0否 1是 */
    private Integer allowAttachment;
    private Integer sortOrder;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
