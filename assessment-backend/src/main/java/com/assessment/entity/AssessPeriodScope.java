package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("assess_period_scope")
public class AssessPeriodScope {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long periodId;
    private String scopeType;
    private Long refId;
    private LocalDateTime createdAt;
}
