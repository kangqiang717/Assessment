package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("assess_audit")
public class AssessAudit {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long fillId;
    private String auditStatus;
    private String auditOpinion;
    private String rejectReason;
    private Long auditorId;
    private String auditorName;
    private String auditorPhone;
    private LocalDateTime auditedAt;
}
