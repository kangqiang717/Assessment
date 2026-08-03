package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_indicator_l2_rule")
public class AssessIndicatorL2Rule extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long l2Id;
    private String ruleName;
    private BigDecimal minValue;
    private BigDecimal maxValue;
    private BigDecimal score;
    private Integer sortOrder;
    private Integer status;
}
