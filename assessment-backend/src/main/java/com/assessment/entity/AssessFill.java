package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_fill")
public class AssessFill extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String fillCode;
    private Long taskId;
    private Long periodId;
    private String evalType;
    private Long subjectId;
    private String fillStatus;
    private BigDecimal totalScore;
    private Integer rankNo;
    private Long submitterId;
    private LocalDateTime submittedAt;
    private String remark;
    private String fillerName;
    private String fillerPhone;
    /** 是否已保存过草稿：0否 1是 */
    private Integer draftSaved;
    private Long createdBy;
}
