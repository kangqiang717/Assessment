package com.assessment.service;

import com.assessment.dto.AssessResultOverviewVO;
import com.assessment.entity.AssessFill;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.SysRole;
import com.assessment.entity.SysUser;
import com.assessment.mapper.AssessFillMapper;
import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.mapper.SysRoleMapper;
import com.assessment.mapper.SysUserMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.assessment.util.AssessPhaseUtil;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class AssessResultOverviewService {

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessFillMapper assessFillMapper;
    private final AssessPeriodScopeService assessPeriodScopeService;
    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;

    public AssessResultOverviewService(AssessPeriodMapper assessPeriodMapper,
                                       AssessFillMapper assessFillMapper,
                                       AssessPeriodScopeService assessPeriodScopeService,
                                       SysUserMapper sysUserMapper,
                                       SysRoleMapper sysRoleMapper,
                                       SysUserRoleMapper sysUserRoleMapper) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessFillMapper = assessFillMapper;
        this.assessPeriodScopeService = assessPeriodScopeService;
        this.sysUserMapper = sysUserMapper;
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
    }

    private static final Map<String, String> CATEGORY_NAMES = new HashMap<>();
    private static final Map<String, String> PERIOD_TYPE_NAMES = new HashMap<>();

    static {
        CATEGORY_NAMES.put("REGION", "区域");
        CATEGORY_NAMES.put("DEPT", "部门");
        CATEGORY_NAMES.put("POST", "岗位");
        PERIOD_TYPE_NAMES.put("WEEK", "周评价");
        PERIOD_TYPE_NAMES.put("MONTH", "月度评价");
        PERIOD_TYPE_NAMES.put("QUARTER", "季度评价");
        PERIOD_TYPE_NAMES.put("HALF_YEAR", "半年评价");
        PERIOD_TYPE_NAMES.put("YEAR", "年度评价");
        PERIOD_TYPE_NAMES.put("DAY", "天评价");
        PERIOD_TYPE_NAMES.put("HOUR", "小时评价");
        PERIOD_TYPE_NAMES.put("HALF_MONTH", "半月评价");
        PERIOD_TYPE_NAMES.put("ONE_TIME", "一次性评价");
    }

    public List<AssessResultOverviewVO> listAll(String fillStatus, String assessPhase) {
        return list(null, null, fillStatus, assessPhase, null, null, null, null);
    }

    /** 合并考核任务/类型/对象筛选的统一样表查询 */
    public List<AssessResultOverviewVO> list(String taskName, String assessCategory, String fillStatus,
                                           String assessPhase, Long userId, String periodType,
                                           String sortField, String sortOrder) {
        LambdaQueryWrapper<AssessPeriod> pq = new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId);
        if (StringUtils.hasText(taskName)) {
            pq.like(AssessPeriod::getPeriodName, taskName.trim());
        }
        if (StringUtils.hasText(assessCategory)) {
            pq.eq(AssessPeriod::getAssessCategory, assessCategory.trim());
        }
        if (StringUtils.hasText(periodType)) {
            pq.eq(AssessPeriod::getPeriodType, periodType.trim());
        }
        List<AssessPeriod> periods = assessPeriodMapper.selectList(pq);
        List<AssessResultOverviewVO> list = new ArrayList<>();
        Set<Long> userRoleIds = userId != null
                ? new HashSet<>(sysUserRoleMapper.selectRoleIdsByUserId(userId)) : Collections.emptySet();
        for (AssessPeriod period : periods) {
            Map<Long, SysUser> userMap = loadTargetUsers(period.getId());
            Map<Long, AssessFill> fillByUser = loadLatestFills(period.getId());
            for (Map.Entry<Long, SysUser> entry : userMap.entrySet()) {
                if (userId != null && !isTargetUser(period.getId(), userId, userRoleIds)) {
                    continue;
                }
                if (userId != null && !userId.equals(entry.getKey())) {
                    continue;
                }
                list.add(buildRow(period, entry.getValue(), fillByUser.get(entry.getKey()),
                        resolveRoleName(entry.getKey(), period.getId())));
            }
        }
        return applyFiltersAndSort(list, fillStatus, assessPhase, sortField, sortOrder);
    }

    public List<AssessResultOverviewVO> listByCategory(String assessCategory, String fillStatus, String assessPhase) {
        if (!StringUtils.hasText(assessCategory)) {
            return listAll(fillStatus, assessPhase);
        }
        LambdaQueryWrapper<AssessPeriod> qw = new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .eq(AssessPeriod::getAssessCategory, assessCategory)
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId);
        List<AssessPeriod> periods = assessPeriodMapper.selectList(qw);
        List<AssessResultOverviewVO> list = new ArrayList<>();
        for (AssessPeriod period : periods) {
            Map<Long, SysUser> userMap = loadTargetUsers(period.getId());
            Map<Long, AssessFill> fillByUser = loadLatestFills(period.getId());
            for (Map.Entry<Long, SysUser> entry : userMap.entrySet()) {
                list.add(buildRow(period, entry.getValue(), fillByUser.get(entry.getKey()),
                        resolveRoleName(entry.getKey(), period.getId())));
            }
        }
        return applyFiltersAndSort(list, fillStatus, assessPhase);
    }

    public List<AssessResultOverviewVO> listByTask(Long periodId, String fillStatus, String assessPhase) {
        AssessPeriod period = assessPeriodMapper.selectById(periodId);
        if (period == null || (period.getIsTemplate() != null && period.getIsTemplate() == 1)) {
            return new ArrayList<>();
        }
        Map<Long, SysUser> userMap = loadTargetUsers(periodId);
        Map<Long, AssessFill> fillByUser = loadLatestFills(periodId);
        List<AssessResultOverviewVO> list = new ArrayList<>();
        for (Map.Entry<Long, SysUser> entry : userMap.entrySet()) {
            list.add(buildRow(period, entry.getValue(), fillByUser.get(entry.getKey()), resolveRoleName(entry.getKey(), periodId)));
        }
        return applyFiltersAndSort(list, fillStatus, assessPhase);
    }

    public List<AssessResultOverviewVO> listByTarget(Long userId, String taskName, String fillStatus, String assessPhase) {
        if (userId == null) {
            return listAll(fillStatus, assessPhase);
        }
        SysUser user = sysUserMapper.selectById(userId);
        if (user == null) {
            return new ArrayList<>();
        }
        Set<Long> userRoleIds = new HashSet<>(sysUserRoleMapper.selectRoleIdsByUserId(userId));
        LambdaQueryWrapper<AssessPeriod> qw = new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId);
        if (StringUtils.hasText(taskName)) {
            qw.like(AssessPeriod::getPeriodName, taskName);
        }
        List<AssessPeriod> periods = assessPeriodMapper.selectList(qw);
        List<AssessResultOverviewVO> list = new ArrayList<>();
        for (AssessPeriod period : periods) {
            if (!isTargetUser(period.getId(), userId, userRoleIds)) {
                continue;
            }
            Map<Long, AssessFill> fillByUser = loadLatestFills(period.getId());
            list.add(buildRow(period, user, fillByUser.get(userId), resolveRoleName(userId, period.getId())));
        }
        return applyFiltersAndSort(list, fillStatus, assessPhase);
    }

    public List<AssessPeriod> listTaskOptions() {
        return assessPeriodMapper.selectList(new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId));
    }

    public List<SysUser> listTargetUserOptions() {
        List<AssessPeriod> periods = assessPeriodMapper.selectList(new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0));
        LinkedHashMap<Long, SysUser> users = new LinkedHashMap<>();
        for (AssessPeriod period : periods) {
            for (SysUser user : loadTargetUsers(period.getId()).values()) {
                users.putIfAbsent(user.getId(), user);
            }
        }
        return new ArrayList<>(users.values());
    }

    private boolean isTargetUser(Long periodId, Long userId, Set<Long> userRoleIds) {
        List<Long> targetUserIds = assessPeriodScopeService.listTargetUserIds(periodId);
        if (targetUserIds.contains(userId)) {
            return true;
        }
        for (Long roleId : assessPeriodScopeService.listTargetRoleIds(periodId)) {
            if (userRoleIds.contains(roleId)) {
                return true;
            }
        }
        return false;
    }

    private Map<Long, SysUser> loadTargetUsers(Long periodId) {
        List<Long> userIds = assessPeriodScopeService.listTargetUserIds(periodId);
        Map<Long, SysUser> map = new LinkedHashMap<>();
        if (userIds.isEmpty()) {
            return map;
        }
        for (SysUser user : sysUserMapper.selectBatchIds(userIds)) {
            map.put(user.getId(), user);
        }
        return map;
    }

    private Map<Long, AssessFill> loadLatestFills(Long periodId) {
        List<AssessFill> fills = assessFillMapper.selectList(new LambdaQueryWrapper<AssessFill>()
                .eq(AssessFill::getPeriodId, periodId)
                .orderByDesc(AssessFill::getUpdatedAt));
        Map<Long, AssessFill> map = new HashMap<>();
        for (AssessFill fill : fills) {
            if (fill.getCreatedBy() != null && !map.containsKey(fill.getCreatedBy())) {
                map.put(fill.getCreatedBy(), fill);
            }
        }
        return map;
    }

    private String resolveRoleName(Long userId, Long periodId) {
        List<Long> roleIds = sysUserRoleMapper.selectRoleIdsByUserId(userId);
        Set<Long> targetRoleIds = new HashSet<>(assessPeriodScopeService.listTargetRoleIds(periodId));
        for (Long roleId : roleIds) {
            if (targetRoleIds.contains(roleId)) {
                SysRole role = sysRoleMapper.selectById(roleId);
                if (role != null) {
                    return role.getRoleName();
                }
            }
        }
        return null;
    }

    private List<AssessResultOverviewVO> applyFiltersAndSort(List<AssessResultOverviewVO> list,
                                                             String fillStatus,
                                                             String assessPhase,
                                                             String sortField,
                                                             String sortOrder) {
        List<AssessResultOverviewVO> filtered = list.stream()
                .filter(vo -> !StringUtils.hasText(fillStatus) || fillStatus.equals(vo.getFillStatus()))
                .filter(vo -> !StringUtils.hasText(assessPhase) || assessPhase.equals(vo.getAssessPhase()))
                .collect(Collectors.toList());
        boolean asc = "asc".equalsIgnoreCase(sortOrder);
        String field = StringUtils.hasText(sortField) ? sortField.trim() : "submittedAt";
        filtered.sort((a, b) -> {
            if ("overdueDays".equals(field)) {
                int oa = a.getOverdueDays() != null ? a.getOverdueDays() : 0;
                int ob = b.getOverdueDays() != null ? b.getOverdueDays() : 0;
                return asc ? Integer.compare(oa, ob) : Integer.compare(ob, oa);
            }
            LocalDateTime sa = a.getSubmittedAt();
            LocalDateTime sb = b.getSubmittedAt();
            if (sa == null && sb == null) {
                return 0;
            }
            if (sa == null) {
                return asc ? -1 : 1;
            }
            if (sb == null) {
                return asc ? 1 : -1;
            }
            return asc ? sa.compareTo(sb) : sb.compareTo(sa);
        });
        return filtered;
    }

    private List<AssessResultOverviewVO> applyFiltersAndSort(List<AssessResultOverviewVO> list,
                                                             String fillStatus,
                                                             String assessPhase) {
        return applyFiltersAndSort(list, fillStatus, assessPhase, "submittedAt", "desc");
    }

    private AssessResultOverviewVO buildRow(AssessPeriod period, SysUser user, AssessFill fill, String roleName) {
        AssessResultOverviewVO vo = new AssessResultOverviewVO();
        vo.setPeriodId(period.getId());
        vo.setTaskCode(period.getPeriodCode());
        vo.setTaskName(period.getPeriodName());
        vo.setPeriodType(period.getPeriodType());
        vo.setPeriodTypeName(PERIOD_TYPE_NAMES.getOrDefault(period.getPeriodType(), period.getPeriodType()));
        vo.setAssessCategory(period.getAssessCategory());
        vo.setAssessCategoryName(CATEGORY_NAMES.getOrDefault(period.getAssessCategory(), period.getAssessCategory()));
        vo.setStartDate(period.getStartDate());
        vo.setEndDate(period.getEndDate());
        vo.setPeriodStatus(period.getStatus());
        String phase = AssessPhaseUtil.resolvePhase(period);
        vo.setAssessPhase(phase);
        vo.setAssessPhaseName(AssessPhaseUtil.phaseName(phase));
        vo.setTargetUserId(user.getId());
        vo.setTargetUserName(user.getRealName());
        vo.setLoginName(user.getUsername());
        vo.setTargetRoleName(roleName);
        if (fill == null) {
            vo.setFillStatus("NOT_FILLED");
            vo.setFillStatusName("未填报");
            vo.setFilled(false);
        } else {
            vo.setFillId(fill.getId());
            vo.setFillStatus(fill.getFillStatus());
            vo.setFillStatusName(fillStatusName(fill.getFillStatus()));
            vo.setTotalScore(fill.getTotalScore());
            vo.setSubmittedAt(fill.getSubmittedAt());
            vo.setFilled("SUBMITTED".equals(fill.getFillStatus()) || "APPROVED".equals(fill.getFillStatus()));
        }
        vo.setOverdueDays(calcOverdueDays(period, fill));
        return vo;
    }

    private static String fillStatusName(String status) {
        if (status == null) {
            return "未填报";
        }
        switch (status) {
            case "DRAFT":
                return "草稿";
            case "SUBMITTED":
                return "已提交";
            case "APPROVED":
                return "已通过";
            case "REJECTED":
                return "已退回";
            default:
                return status;
        }
    }

    private static Integer calcOverdueDays(AssessPeriod period, AssessFill fill) {
        if (period.getEndDate() == null) {
            return null;
        }
        LocalDate today = LocalDate.now();
        if (!today.isAfter(period.getEndDate())) {
            return 0;
        }
        if (fill != null && ("SUBMITTED".equals(fill.getFillStatus()) || "APPROVED".equals(fill.getFillStatus()))) {
            return 0;
        }
        return (int) ChronoUnit.DAYS.between(period.getEndDate(), today);
    }
}
