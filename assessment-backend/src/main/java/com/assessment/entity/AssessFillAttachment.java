package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("assess_fill_attachment")
public class AssessFillAttachment {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long fillId;
    /** 填报明细ID，可为空表示整单附件 */
    private Long fillDetailId;
    private String fileName;
    private String filePath;
    private Long fileSize;
    private String fileType;
    private Long uploadedBy;
    private LocalDateTime createdAt;
}
