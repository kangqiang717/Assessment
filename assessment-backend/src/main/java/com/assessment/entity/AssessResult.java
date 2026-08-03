package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("assess_result")
public class AssessResult {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String resultCode;
    private Long periodId;
    private String evalType;
    private Long subjectId;
    private Long fillId;
    private Long taskId;
    private BigDecimal totalScore;
    private Integer rankNo;
    private String publishStatus;
    private LocalDateTime publishedAt;
    private String resultDetail;
    private LocalDateTime generatedAt;

    @TableField(fill = com.baomidou.mybatisplus.annotation.FieldFill.INSERT)
    private LocalDateTime createdAt;

    @TableField(fill = com.baomidou.mybatisplus.annotation.FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;
}
