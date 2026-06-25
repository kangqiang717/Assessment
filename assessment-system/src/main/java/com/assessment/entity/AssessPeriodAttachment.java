package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("assess_period_attachment")
public class AssessPeriodAttachment {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long periodId;
    private String fileName;
    private String filePath;
    private Long fileSize;
    private String fileType;
    private Long uploadedBy;
    private LocalDateTime createdAt;
}
