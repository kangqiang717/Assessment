package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_indicator")
public class AssessIndicator extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String indicatorCode;
    private String indicatorName;
    private String indicatorType;
    private String category;
    private String unit;
    private BigDecimal weight;
    private String formulaExpr;
    private String formulaDesc;
    /** A类：数据源 */
    private Long datasourceId;
    /** A类：库名/Catalog */
    private String dbCatalog;
    /** A类：Schema（可选） */
    private String dbSchema;
    /** A类：取数 SQL */
    private String querySql;
    private String applicableTypes;
    private Integer isRequired;
    private Integer versionNo;
    private Integer status;
    private String remark;
}
