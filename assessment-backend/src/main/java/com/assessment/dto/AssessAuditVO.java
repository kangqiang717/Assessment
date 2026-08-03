package com.assessment.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class AssessAuditVO {

    private Long id;
    private Long fillId;
    private String auditStatus;
    private String auditOpinion;
    private String rejectReason;
    private Long auditorId;
    private String auditorName;
    private String auditorPhone;
    /** FILL=填报记录 AUDIT=审核记录 */
    private String recordType;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime auditedAt;
}
