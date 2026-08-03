package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("assess_fill_detail")
public class AssessFillDetail {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long fillId;
    private Long indicatorId;
    private String indicatorType;
    private BigDecimal autoValue;
    private BigDecimal fillValue;
    private BigDecimal score;
    private String manualRemark;
    private Long snapshotId;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
