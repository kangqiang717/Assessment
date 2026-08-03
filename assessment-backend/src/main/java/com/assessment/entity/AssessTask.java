package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_task")
public class AssessTask extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String taskCode;
    private Long periodId;
    private String evalType;
    private Long subjectId;
    private Long modelId;
    private Long assigneeId;
    private String taskStatus;
    private LocalDate dueDate;
    private String remark;
    private Long createdBy;
}
