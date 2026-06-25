package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Data
public class AssessFillDetailVO {

    private Long id;
    private Long fillId;
    private Long indicatorId;
    private Long periodItemId;
    private String indicatorCode;
    private String indicatorName;
    private String indicatorType;
    private String dataSourceType;
    private String assessContent;
    private String evaluationStandard;
    private BigDecimal scoreWeight;
    private Integer allowAttachment;
    private Long datasourceId;
    private String dbCatalog;
    private String dbSchema;
    private String querySql;
    /** 自评得分（部门管理员填报值） */
    private BigDecimal fillValue;
    /** 审核得分（人工填报或审核录入） */
    private BigDecimal score;
    private String manualRemark;
    private List<AssessFillAttachmentDTO> attachments = new ArrayList<>();
}
