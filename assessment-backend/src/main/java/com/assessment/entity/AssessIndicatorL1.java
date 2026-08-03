package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_indicator_l1")
public class AssessIndicatorL1 extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String indicatorCode;
    private String indicatorName;
    private String terminology;
    private Integer sortOrder;
    private Integer status;
    private String remark;
}
