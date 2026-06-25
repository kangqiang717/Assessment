package com.assessment.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class PeriodScopeConfigVO {

    private Long periodId;
    private List<ScopeOptionVO> subjects = new ArrayList<>();
    private List<ScopeOptionVO> targets = new ArrayList<>();
    private List<ScopeOptionVO> roles = new ArrayList<>();
    private List<Long> selectedSubjectIds = new ArrayList<>();
    private List<Long> selectedTargetIds = new ArrayList<>();
    /** @deprecated 兼容旧数据：考核主体角色 */
    private Long selectedSubjectRoleId;
    private List<Long> selectedTargetRoleIds = new ArrayList<>();
    /** 考核主体用户（单选） */
    private Long selectedSubjectUserId;
    /** 考核对象用户（多选） */
    private List<Long> selectedTargetUserIds = new ArrayList<>();
}
