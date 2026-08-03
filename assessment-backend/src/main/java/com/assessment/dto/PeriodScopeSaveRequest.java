package com.assessment.dto;

import lombok.Data;

import java.util.List;

@Data
public class PeriodScopeSaveRequest {

    private List<Long> subjectIds;
    private List<Long> targetIds;
    /** 考核主体用户（单选） */
    private Long subjectUserId;
    /** @deprecated 兼容旧数据：考核主体角色 */
    private Long subjectRoleId;
    /** 考核对象角色（多选） */
    private List<Long> targetRoleIds;
    /** 考核对象用户（多选） */
    private List<Long> targetUserIds;
}
