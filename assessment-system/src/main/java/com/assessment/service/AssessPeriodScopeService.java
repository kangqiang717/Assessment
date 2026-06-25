package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.PeriodScopeConfigVO;
import com.assessment.dto.PeriodScopeSaveRequest;
import com.assessment.dto.ScopeOptionVO;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.AssessPeriodScope;
import com.assessment.entity.AssessSubject;
import com.assessment.entity.AssessTarget;
import com.assessment.entity.SysOrg;
import com.assessment.entity.SysRole;
import com.assessment.entity.SysUser;
import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.mapper.AssessPeriodScopeMapper;
import com.assessment.mapper.AssessSubjectMapper;
import com.assessment.mapper.AssessTargetMapper;
import com.assessment.mapper.SysOrgMapper;
import com.assessment.mapper.SysRoleMapper;
import com.assessment.mapper.SysUserMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.assessment.util.UserOrgDisplayUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class AssessPeriodScopeService {

    public static final String SCOPE_SUBJECT = "SUBJECT";
    public static final String SCOPE_TARGET = "TARGET";
    public static final String SCOPE_SUBJECT_USER = "SUBJECT_USER";
    public static final String SCOPE_TARGET_USER = "TARGET_USER";
    public static final String SCOPE_SUBJECT_ROLE = "SUBJECT_ROLE";
    public static final String SCOPE_TARGET_ROLE = "TARGET_ROLE";

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessPeriodScopeMapper assessPeriodScopeMapper;
    private final AssessSubjectMapper assessSubjectMapper;
    private final AssessTargetMapper assessTargetMapper;
    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;
    private final SysOrgMapper sysOrgMapper;

    public AssessPeriodScopeService(AssessPeriodMapper assessPeriodMapper,
                                    AssessPeriodScopeMapper assessPeriodScopeMapper,
                                    AssessSubjectMapper assessSubjectMapper,
                                    AssessTargetMapper assessTargetMapper,
                                    SysUserMapper sysUserMapper,
                                    SysRoleMapper sysRoleMapper,
                                    SysUserRoleMapper sysUserRoleMapper,
                                    SysOrgMapper sysOrgMapper) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessPeriodScopeMapper = assessPeriodScopeMapper;
        this.assessSubjectMapper = assessSubjectMapper;
        this.assessTargetMapper = assessTargetMapper;
        this.sysUserMapper = sysUserMapper;
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
        this.sysOrgMapper = sysOrgMapper;
    }

    public PeriodScopeConfigVO getConfig(Long periodId) {
        ensurePeriod(periodId);
        Set<Long> selectedSubjects = loadRefIds(periodId, SCOPE_SUBJECT);
        Set<Long> selectedTargets = loadRefIds(periodId, SCOPE_TARGET);
        Long subjectRoleId = firstRefId(periodId, SCOPE_SUBJECT_ROLE);
        List<Long> targetRoleIds = new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET_ROLE));

        PeriodScopeConfigVO vo = new PeriodScopeConfigVO();
        vo.setPeriodId(periodId);
        vo.setSelectedSubjectIds(new ArrayList<>(selectedSubjects));
        vo.setSelectedTargetIds(new ArrayList<>(selectedTargets));
        vo.setSelectedSubjectRoleId(subjectRoleId);
        vo.setSelectedTargetRoleIds(targetRoleIds);
        vo.setSelectedSubjectUserId(firstRefId(periodId, SCOPE_SUBJECT_USER));
        vo.setSelectedTargetUserIds(new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET_USER)));

        List<SysRole> roles = sysRoleMapper.selectList(new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getStatus, 1)
                .orderByAsc(SysRole::getSortOrder));
        Set<Long> selectedRoleSet = new HashSet<>();
        if (subjectRoleId != null) {
            selectedRoleSet.add(subjectRoleId);
        }
        selectedRoleSet.addAll(targetRoleIds);
        for (SysRole role : roles) {
            ScopeOptionVO opt = new ScopeOptionVO();
            opt.setId(role.getId());
            opt.setCode(role.getRoleCode());
            opt.setName(role.getRoleName());
            opt.setSelected(selectedRoleSet.contains(role.getId()));
            vo.getRoles().add(opt);
        }

        List<AssessSubject> subjects = assessSubjectMapper.selectList(
                new LambdaQueryWrapper<AssessSubject>()
                        .and(w -> w.eq(AssessSubject::getStatus, 1).or().isNull(AssessSubject::getStatus))
                        .orderByAsc(AssessSubject::getSortOrder));
        for (AssessSubject s : subjects) {
            ScopeOptionVO opt = new ScopeOptionVO();
            opt.setId(s.getId());
            opt.setCode(s.getSubjectCode());
            opt.setName(s.getSubjectName());
            opt.setExtra(s.getSubjectType());
            opt.setSelected(selectedSubjects.contains(s.getId()));
            vo.getSubjects().add(opt);
        }

        List<AssessTarget> targets = assessTargetMapper.selectList(
                new LambdaQueryWrapper<AssessTarget>().orderByAsc(AssessTarget::getSortOrder));
        for (AssessTarget t : targets) {
            ScopeOptionVO opt = new ScopeOptionVO();
            opt.setId(t.getId());
            opt.setParentId(t.getParentId());
            opt.setCode(t.getTargetCode());
            opt.setName(t.getTargetName());
            opt.setSelected(selectedTargets.contains(t.getId()));
            vo.getTargets().add(opt);
        }
        return vo;
    }

    @Transactional
    public void saveConfig(Long periodId, PeriodScopeSaveRequest request) {
        ensurePeriod(periodId);
        assessPeriodScopeMapper.delete(new LambdaQueryWrapper<AssessPeriodScope>()
                .eq(AssessPeriodScope::getPeriodId, periodId));
        if (request.getSubjectRoleId() != null) {
            insertScope(periodId, SCOPE_SUBJECT_ROLE, request.getSubjectRoleId());
        }
        if (request.getTargetRoleIds() != null) {
            for (Long roleId : request.getTargetRoleIds()) {
                insertScope(periodId, SCOPE_TARGET_ROLE, roleId);
            }
        }
        if (request.getSubjectIds() != null) {
            for (Long refId : request.getSubjectIds()) {
                insertScope(periodId, SCOPE_SUBJECT, refId);
            }
        }
        if (request.getTargetIds() != null) {
            for (Long refId : request.getTargetIds()) {
                insertScope(periodId, SCOPE_TARGET, refId);
            }
        }
        if (request.getSubjectUserId() != null) {
            insertScope(periodId, SCOPE_SUBJECT_USER, request.getSubjectUserId());
        }
        if (request.getTargetUserIds() != null) {
            for (Long userId : request.getTargetUserIds()) {
                insertScope(periodId, SCOPE_TARGET_USER, userId);
            }
        }
    }

    public boolean isConfigured(Long periodId) {
        if (firstRefId(periodId, SCOPE_SUBJECT_USER) == null
                && firstRefId(periodId, SCOPE_SUBJECT_ROLE) == null) {
            return false;
        }
        if (!loadRefIds(periodId, SCOPE_TARGET_USER).isEmpty()) {
            return true;
        }
        return !loadRefIds(periodId, SCOPE_TARGET_ROLE).isEmpty();
    }

    public List<String> listSubjectUserNames(Long periodId) {
        Long userId = firstRefId(periodId, SCOPE_SUBJECT_USER);
        if (userId != null) {
            SysUser user = sysUserMapper.selectById(userId);
            List<String> names = new ArrayList<>();
            if (user != null) {
                names.add(user.getRealName() + "（" + user.getUsername() + "）");
            }
            return names;
        }
        Long roleId = firstRefId(periodId, SCOPE_SUBJECT_ROLE);
        if (roleId != null) {
            SysRole role = sysRoleMapper.selectById(roleId);
            if (role != null) {
                List<String> names = new ArrayList<>();
                names.add(role.getRoleName() + "（" + role.getRoleCode() + "）");
                return names;
            }
        }
        return listSubjectNames(periodId);
    }

    public List<String> listTargetUserNames(Long periodId) {
        List<Long> roleIds = new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET_ROLE));
        if (!roleIds.isEmpty()) {
            List<String> names = new ArrayList<>();
            for (SysRole role : sysRoleMapper.selectBatchIds(roleIds)) {
                names.add(role.getRoleName() + "（" + role.getRoleCode() + "）");
            }
            return names;
        }
        List<Long> ids = new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET_USER));
        if (ids.isEmpty()) {
            return listTargetNames(periodId);
        }
        List<String> names = new ArrayList<>();
        for (SysUser user : sysUserMapper.selectBatchIds(ids)) {
            names.add(user.getRealName() + "（" + user.getUsername() + "）");
        }
        return names;
    }

    public List<Long> listTargetUserIds(Long periodId) {
        LinkedHashSet<Long> userIds = new LinkedHashSet<>();
        for (Long roleId : loadRefIds(periodId, SCOPE_TARGET_ROLE)) {
            userIds.addAll(sysUserRoleMapper.selectUserIdsByRoleId(roleId));
        }
        userIds.addAll(loadRefIds(periodId, SCOPE_TARGET_USER));
        return new ArrayList<>(userIds);
    }

    public List<Long> listSubjectRoleIds(Long periodId) {
        List<Long> ids = new ArrayList<>();
        Long roleId = firstRefId(periodId, SCOPE_SUBJECT_ROLE);
        if (roleId != null) {
            ids.add(roleId);
        }
        return ids;
    }

    public List<Long> listTargetRoleIds(Long periodId) {
        return new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET_ROLE));
    }

    /** 考核主体展示名：优先取配置的主体用户所属组织机构 */
    public String resolveSubjectOrgName(Long periodId) {
        Long subjectUserId = firstRefId(periodId, SCOPE_SUBJECT_USER);
        if (subjectUserId != null) {
            SysUser user = sysUserMapper.selectById(subjectUserId);
            String orgName = UserOrgDisplayUtil.resolveOrgName(user, sysOrgMapper);
            if (org.springframework.util.StringUtils.hasText(orgName)) {
                return orgName;
            }
        }
        Long subjectRoleId = firstRefId(periodId, SCOPE_SUBJECT_ROLE);
        if (subjectRoleId != null) {
            List<Long> userIds = sysUserRoleMapper.selectUserIdsByRoleId(subjectRoleId);
            if (!userIds.isEmpty()) {
                SysUser user = sysUserMapper.selectById(userIds.get(0));
                String orgName = UserOrgDisplayUtil.resolveOrgName(user, sysOrgMapper);
                if (org.springframework.util.StringUtils.hasText(orgName)) {
                    return orgName;
                }
            }
            SysRole role = sysRoleMapper.selectById(subjectRoleId);
            if (role != null) {
                return role.getRoleName();
            }
        }
        return "";
    }

    private Long firstRefId(Long periodId, String scopeType) {
        List<AssessPeriodScope> list = assessPeriodScopeMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodScope>()
                        .eq(AssessPeriodScope::getPeriodId, periodId)
                        .eq(AssessPeriodScope::getScopeType, scopeType)
                        .last("LIMIT 1"));
        return list.isEmpty() ? null : list.get(0).getRefId();
    }

    public List<Long> listSubjectIds(Long periodId) {
        return new ArrayList<>(loadRefIds(periodId, SCOPE_SUBJECT));
    }

    public List<String> listSubjectNames(Long periodId) {
        List<Long> ids = listSubjectIds(periodId);
        if (ids.isEmpty()) {
            return new ArrayList<>();
        }
        return assessSubjectMapper.selectBatchIds(ids).stream()
                .map(AssessSubject::getSubjectName)
                .collect(Collectors.toList());
    }

    public void deleteByPeriodId(Long periodId) {
        assessPeriodScopeMapper.delete(new LambdaQueryWrapper<AssessPeriodScope>()
                .eq(AssessPeriodScope::getPeriodId, periodId));
    }

    public List<String> listTargetNames(Long periodId) {
        List<Long> ids = new ArrayList<>(loadRefIds(periodId, SCOPE_TARGET));
        if (ids.isEmpty()) {
            return new ArrayList<>();
        }
        return assessTargetMapper.selectBatchIds(ids).stream()
                .map(AssessTarget::getTargetName)
                .collect(Collectors.toList());
    }

    private void insertScope(Long periodId, String scopeType, Long refId) {
        AssessPeriodScope scope = new AssessPeriodScope();
        scope.setPeriodId(periodId);
        scope.setScopeType(scopeType);
        scope.setRefId(refId);
        assessPeriodScopeMapper.insert(scope);
    }

    private Set<Long> loadRefIds(Long periodId, String scopeType) {
        return assessPeriodScopeMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodScope>()
                        .eq(AssessPeriodScope::getPeriodId, periodId)
                        .eq(AssessPeriodScope::getScopeType, scopeType))
                .stream().map(AssessPeriodScope::getRefId).collect(Collectors.toSet());
    }

    private void ensurePeriod(Long periodId) {
        AssessPeriod period = assessPeriodMapper.selectById(periodId);
        if (period == null || (period.getIsTemplate() != null && period.getIsTemplate() == 1)) {
            throw new BusinessException("考核任务不存在");
        }
    }
}
