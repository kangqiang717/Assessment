package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_indicator_l2")
public class AssessIndicatorL2 extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long l1Id;
    private Long subjectId;
    private String indicatorCode;
    private String versionNo;
    private String indicatorName;
    private BigDecimal score;
    private Integer sortOrder;
    private String reportTemplate;
    private Integer status;
    private String assessCriteria;
    private String scoringStandard;
    private String advancedTargetRef;
    private String provinceTargetRef;
    private String remark;
}
