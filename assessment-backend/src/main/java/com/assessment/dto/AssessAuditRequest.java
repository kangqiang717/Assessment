package com.assessment.dto;

import lombok.Data;

@Data
public class AssessAuditRequest {

    /** true=通过 false=驳回 */
    private Boolean approved;
    private String auditOpinion;
    private String rejectReason;
    private String auditorName;
    private String auditorPhone;
}
