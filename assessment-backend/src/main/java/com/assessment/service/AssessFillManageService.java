package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.*;
import com.assessment.entity.*;
import com.assessment.mapper.*;
import com.assessment.util.CurrentUserRoles;
import com.assessment.util.CurrentUserUtil;
import com.assessment.util.UserOrgDisplayUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.assessment.util.FileStorageUtil;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class AssessFillManageService {

    private static final Long DEMO_DEPT_USER_ID = 3L;
    private static final Long DEMO_PLATFORM_USER_ID = 2L;

    private static final Map<String, String> PERIOD_TYPE_NAMES = new HashMap<>();

    static {
        PERIOD_TYPE_NAMES.put("WEEK", "周评价");
        PERIOD_TYPE_NAMES.put("MONTH", "月度评价");
        PERIOD_TYPE_NAMES.put("QUARTER", "季度评价");
        PERIOD_TYPE_NAMES.put("HALF_YEAR", "半年评价");
        PERIOD_TYPE_NAMES.put("YEAR", "年度评价");
        PERIOD_TYPE_NAMES.put("DAY", "天评价");
        PERIOD_TYPE_NAMES.put("HOUR", "小时评价");
        PERIOD_TYPE_NAMES.put("HALF_MONTH", "半月评价");
        PERIOD_TYPE_NAMES.put("ONE_TIME", "一次性评价");
        PERIOD_TYPE_NAMES.put("CUSTOM", "自定义");
    }

    private final AssessFillMapper assessFillMapper;
    private final AssessFillDetailMapper assessFillDetailMapper;
    private final AssessAuditMapper assessAuditMapper;
    private final AssessTaskMapper assessTaskMapper;
    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessPeriodItemMapper assessPeriodItemMapper;
    private final AssessIndicatorMapper assessIndicatorMapper;
    private final AssessIndicatorL2Mapper assessIndicatorL2Mapper;
    private final AssessPeriodScopeService assessPeriodScopeService;
    private final AssessFillAttachmentMapper assessFillAttachmentMapper;
    private final SysUserMapper sysUserMapper;
    private final SysOrgMapper sysOrgMapper;
    private final FileStorageUtil fileStorageUtil;

    public AssessFillManageService(AssessFillMapper assessFillMapper,
                                   AssessFillDetailMapper assessFillDetailMapper,
                                   AssessAuditMapper assessAuditMapper,
                                   AssessTaskMapper assessTaskMapper,
                                   AssessPeriodMapper assessPeriodMapper,
                                   AssessPeriodItemMapper assessPeriodItemMapper,
                                   AssessIndicatorMapper assessIndicatorMapper,
                                   AssessIndicatorL2Mapper assessIndicatorL2Mapper,
                                   AssessPeriodScopeService assessPeriodScopeService,
                                   AssessFillAttachmentMapper assessFillAttachmentMapper,
                                   SysUserMapper sysUserMapper,
                                   SysOrgMapper sysOrgMapper,
                                   FileStorageUtil fileStorageUtil) {
        this.assessFillMapper = assessFillMapper;
        this.assessFillDetailMapper = assessFillDetailMapper;
        this.assessAuditMapper = assessAuditMapper;
        this.assessTaskMapper = assessTaskMapper;
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessPeriodItemMapper = assessPeriodItemMapper;
        this.assessIndicatorMapper = assessIndicatorMapper;
        this.assessIndicatorL2Mapper = assessIndicatorL2Mapper;
        this.assessPeriodScopeService = assessPeriodScopeService;
        this.assessFillAttachmentMapper = assessFillAttachmentMapper;
        this.sysUserMapper = sysUserMapper;
        this.sysOrgMapper = sysOrgMapper;
        this.fileStorageUtil = fileStorageUtil;
    }

    public Page<AssessFillVO> page(long page, long size, String evalType, String mode,
                                   Long periodId, String fillStatus, String listTab,
                                   String taskName, String taskCode, String periodType,
                                   String assessCategory) {
        LambdaQueryWrapper<AssessFill> qw = new LambdaQueryWrapper<AssessFill>()
                .orderByDesc(AssessFill::getUpdatedAt);
        if (StringUtils.hasText(evalType)) {
            qw.eq(AssessFill::getEvalType, evalType);
        }
        if (periodId != null) {
            qw.eq(AssessFill::getPeriodId, periodId);
        }
        applyTextFilters(qw, taskName, taskCode, periodType, assessCategory);
        applyModeFilter(qw, mode, fillStatus, listTab);
        Page<AssessFill> raw = assessFillMapper.selectPage(new Page<>(page, size), qw);
        Page<AssessFillVO> voPage = new Page<>(page, size, raw.getTotal());
        voPage.setRecords(toVoList(raw.getRecords(), false));
        return voPage;
    }

    private void applyTextFilters(LambdaQueryWrapper<AssessFill> qw,
                                  String taskName, String taskCode, String periodType,
                                  String assessCategory) {
        List<Long> periodIds = null;
        if (StringUtils.hasText(taskName) || StringUtils.hasText(periodType) || StringUtils.hasText(assessCategory)) {
            LambdaQueryWrapper<AssessPeriod> pq = new LambdaQueryWrapper<AssessPeriod>()
                    .eq(AssessPeriod::getIsTemplate, 0);
            if (StringUtils.hasText(taskName)) {
                pq.like(AssessPeriod::getPeriodName, taskName.trim());
            }
            if (StringUtils.hasText(periodType)) {
                pq.eq(AssessPeriod::getPeriodType, periodType.trim());
            }
            if (StringUtils.hasText(assessCategory)) {
                pq.eq(AssessPeriod::getAssessCategory, assessCategory.trim());
            }
            periodIds = assessPeriodMapper.selectList(pq).stream()
                    .map(AssessPeriod::getId).collect(Collectors.toList());
            if (periodIds.isEmpty()) {
                qw.eq(AssessFill::getId, -1L);
                return;
            }
            qw.in(AssessFill::getPeriodId, periodIds);
        }
        if (StringUtils.hasText(taskCode)) {
            List<Long> taskIds = assessTaskMapper.selectList(new LambdaQueryWrapper<AssessTask>()
                            .like(AssessTask::getTaskCode, taskCode.trim()))
                    .stream().map(AssessTask::getId).collect(Collectors.toList());
            if (taskIds.isEmpty()) {
                qw.eq(AssessFill::getId, -1L);
                return;
            }
            qw.in(AssessFill::getTaskId, taskIds);
        }
    }

    public List<AssessTaskBriefVO> listPendingTasks(String evalType, Long periodId) {
        assertDeptAdmin();
        Long userId = CurrentUserUtil.getUserIdOrDefault(DEMO_DEPT_USER_ID);
        LambdaQueryWrapper<AssessTask> qw = new LambdaQueryWrapper<AssessTask>()
                .in(AssessTask::getTaskStatus, "PENDING", "IN_PROGRESS")
                .eq(AssessTask::getAssigneeId, userId)
                .orderByDesc(AssessTask::getCreatedAt);
        if (StringUtils.hasText(evalType)) {
            qw.eq(AssessTask::getEvalType, evalType);
        }
        if (periodId != null) {
            qw.eq(AssessTask::getPeriodId, periodId);
        }
        List<AssessTask> tasks = assessTaskMapper.selectList(qw);
        Set<Long> filledTaskIds = assessFillMapper.selectList(null).stream()
                .map(AssessFill::getTaskId).collect(Collectors.toSet());
        Map<Long, String> periodNames = loadPeriodNames(tasks);
        List<AssessTaskBriefVO> list = new ArrayList<>();
        for (AssessTask task : tasks) {
            if (filledTaskIds.contains(task.getId())) {
                continue;
            }
            AssessTaskBriefVO vo = toTaskBrief(task, periodNames);
            list.add(vo);
        }
        return list;
    }

    public AssessFillVO getVo(Long id) {
        AssessFill fill = getFill(id);
        return toVo(fill, true);
    }

    @Transactional
    public AssessFillVO createFromTask(Long taskId) {
        assertDeptAdmin();
        AssessTask task = assessTaskMapper.selectById(taskId);
        if (task == null) {
            throw new BusinessException("考核任务不存在");
        }
        return createFillFromTaskInternal(task, CurrentUserUtil.getUserIdOrDefault(DEMO_DEPT_USER_ID));
    }

    /** 任务下发时自动创建填报单（无需部门管理员角色校验） */
    @Transactional
    public AssessFillVO autoCreateFillFromTask(AssessTask task) {
        if (task == null || task.getAssigneeId() == null) {
            return null;
        }
        if (assessFillMapper.selectCount(new LambdaQueryWrapper<AssessFill>()
                .eq(AssessFill::getTaskId, task.getId())) > 0) {
            return null;
        }
        return createFillFromTaskInternal(task, task.getAssigneeId());
    }

    @Transactional
    public AssessFillVO save(Long id, AssessFillSaveRequest request, boolean auditMode) {
        AssessFill fill = getFill(id);
        assertPeriodActive(fill.getPeriodId());
        if (auditMode) {
            assertPlatformAdmin();
            if (!"SUBMITTED".equals(fill.getFillStatus())) {
                throw new BusinessException("仅待审核填报可修改得分");
            }
        } else {
            assertDeptAdmin();
            if (!canEdit(fill)) {
                throw new BusinessException("当前状态不可编辑");
            }
        }
        if (request.getRemark() != null) {
            fill.setRemark(request.getRemark());
        }
        if (!auditMode) {
            if (request.getFillerName() != null) {
                fill.setFillerName(StringUtils.hasText(request.getFillerName()) ? request.getFillerName().trim() : null);
            }
            if (request.getFillerPhone() != null) {
                String phone = StringUtils.hasText(request.getFillerPhone()) ? request.getFillerPhone().trim() : null;
                validateContactPhone(phone);
                fill.setFillerPhone(phone);
            }
            fill.setDraftSaved(1);
        }
        if (request.getDetails() != null) {
            Map<Long, AssessPeriodItem> itemByL2 = loadPeriodItemMap(fill.getPeriodId());
            for (AssessFillSaveRequest.DetailItem item : request.getDetails()) {
                if (item.getId() == null) {
                    continue;
                }
                AssessFillDetail detail = assessFillDetailMapper.selectById(item.getId());
                if (detail == null || !id.equals(detail.getFillId())) {
                    continue;
                }
                if (!auditMode && "A".equals(detail.getIndicatorType())) {
                    continue;
                }
                BigDecimal maxScore = resolveMaxScore(detail, itemByL2);
                if (item.getScore() != null) {
                    validateScore(item.getScore(), maxScore);
                    detail.setScore(item.getScore());
                    if (!auditMode) {
                        detail.setFillValue(item.getScore());
                    }
                } else if (auditMode) {
                    detail.setScore(null);
                    detail.setFillValue(null);
                }
                if (item.getManualRemark() != null) {
                    detail.setManualRemark(item.getManualRemark());
                }
                assessFillDetailMapper.updateById(detail);
            }
            recalcTotalScore(id);
        }
        assessFillMapper.updateById(fill);
        return getVo(id);
    }

    @Transactional
    public AssessFillAttachmentDTO uploadDetailAttachment(Long fillId, Long detailId, MultipartFile file)
            throws Exception {
        assertDeptAdmin();
        AssessFill fill = getFill(fillId);
        if (!canEdit(fill)) {
            throw new BusinessException("当前状态不可上传附件");
        }
        AssessFillDetail detail = assessFillDetailMapper.selectById(detailId);
        if (detail == null || !fillId.equals(detail.getFillId())) {
            throw new BusinessException("明细不存在");
        }
        AssessPeriodItem periodItem = findPeriodItem(fill.getPeriodId(), detail);
        if (periodItem == null || periodItem.getAllowAttachment() == null || periodItem.getAllowAttachment() != 1) {
            throw new BusinessException("该指标不允许上传附件");
        }
        String path = fileStorageUtil.store(file, "fill/" + fillId + "/" + detailId);
        AssessFillAttachment att = new AssessFillAttachment();
        att.setFillId(fillId);
        att.setFillDetailId(detailId);
        att.setFileName(file.getOriginalFilename());
        att.setFilePath(path);
        att.setFileSize(file.getSize());
        att.setFileType(FileStorageUtil.resolveStoredFileType(file));
        att.setUploadedBy(CurrentUserUtil.getUserIdOrDefault(DEMO_DEPT_USER_ID));
        assessFillAttachmentMapper.insert(att);
        touchFillUpdated(fillId);
        return toAttDto(att);
    }

    public void deleteDetailAttachment(Long fillId, Long attachmentId) {
        assertDeptAdmin();
        AssessFill fill = getFill(fillId);
        if (!canEdit(fill)) {
            throw new BusinessException("当前状态不可删除附件");
        }
        AssessFillAttachment att = assessFillAttachmentMapper.selectById(attachmentId);
        if (att == null || !fillId.equals(att.getFillId())) {
            throw new BusinessException("附件不存在");
        }
        assessFillAttachmentMapper.deleteById(attachmentId);
        touchFillUpdated(fillId);
    }

    @Transactional
    public AssessFillVO submit(Long id) {
        assertDeptAdmin();
        AssessFill fill = getFill(id);
        assertPeriodActive(fill.getPeriodId());
        if (!canEdit(fill)) {
            throw new BusinessException("当前状态不可提交");
        }
        if (fill.getDraftSaved() == null || fill.getDraftSaved() != 1) {
            throw new BusinessException("请先保存填报内容后再提交");
        }
        recalcTotalScore(id);
        fill = getFill(id);
        LocalDateTime submittedAt = LocalDateTime.now();
        fill.setFillStatus("SUBMITTED");
        fill.setSubmitterId(CurrentUserUtil.getUserIdOrDefault(DEMO_DEPT_USER_ID));
        fill.setSubmittedAt(submittedAt);
        assessFillMapper.updateById(fill);
        insertFillSubmitRecord(fill, submittedAt);
        return getVo(id);
    }

    @Transactional
    public AssessFillVO audit(Long id, AssessAuditRequest request) {
        assertPlatformAdmin();
        AssessFill fill = getFill(id);
        if (!"SUBMITTED".equals(fill.getFillStatus())) {
            throw new BusinessException("仅待审核的填报可审批");
        }
        if (request.getApproved() == null) {
            throw new BusinessException("请指定审核结果");
        }
        if (!StringUtils.hasText(request.getAuditOpinion())) {
            throw new BusinessException("请填写审核意见");
        }
        String auditorPhone = StringUtils.hasText(request.getAuditorPhone()) ? request.getAuditorPhone().trim() : null;
        validateContactPhone(auditorPhone);
        AssessAudit audit = new AssessAudit();
        audit.setFillId(id);
        audit.setAuditorId(CurrentUserUtil.getUserIdOrDefault(DEMO_PLATFORM_USER_ID));
        audit.setAuditorName(StringUtils.hasText(request.getAuditorName()) ? request.getAuditorName().trim() : null);
        audit.setAuditorPhone(auditorPhone);
        audit.setAuditedAt(LocalDateTime.now());
        audit.setAuditOpinion(request.getAuditOpinion());
        if (Boolean.TRUE.equals(request.getApproved())) {
            audit.setAuditStatus("APPROVED");
            fill.setFillStatus("APPROVED");
        } else {
            audit.setAuditStatus("REJECTED");
            audit.setRejectReason(request.getAuditOpinion());
            fill.setFillStatus("REJECTED");
        }
        assessAuditMapper.insert(audit);
        assessFillMapper.updateById(fill);
        AssessTask task = assessTaskMapper.selectById(fill.getTaskId());
        if (task != null && "APPROVED".equals(fill.getFillStatus())) {
            task.setTaskStatus("COMPLETED");
            assessTaskMapper.updateById(task);
        }
        return getVo(id);
    }

    private AssessFillVO createFillFromTaskInternal(AssessTask task, Long createdBy) {
        assertPeriodActive(task.getPeriodId());
        if ("PAUSED".equals(task.getTaskStatus())) {
            throw new BusinessException("考核任务已暂停，无法填报");
        }
        if (assessFillMapper.selectCount(new LambdaQueryWrapper<AssessFill>()
                .eq(AssessFill::getTaskId, task.getId())) > 0) {
            throw new BusinessException("该任务已存在填报单");
        }
        AssessFill fill = new AssessFill();
        fill.setFillCode(generateFillCode(task.getId()));
        fill.setTaskId(task.getId());
        fill.setPeriodId(task.getPeriodId());
        fill.setEvalType(task.getEvalType());
        fill.setSubjectId(task.getSubjectId());
        fill.setFillStatus("DRAFT");
        fill.setDraftSaved(0);
        fill.setCreatedBy(createdBy);
        assessFillMapper.insert(fill);
        initDetailsFromPeriodItems(fill);
        task.setTaskStatus("IN_PROGRESS");
        assessTaskMapper.updateById(task);
        return getVo(fill.getId());
    }

    private void applyModeFilter(LambdaQueryWrapper<AssessFill> qw, String mode, String fillStatus, String listTab) {
        if (StringUtils.hasText(fillStatus)) {
            qw.eq(AssessFill::getFillStatus, fillStatus);
        } else if ("audit".equalsIgnoreCase(mode)) {
            if ("done".equalsIgnoreCase(listTab)) {
                qw.in(AssessFill::getFillStatus, "APPROVED", "REJECTED");
            } else {
                assertPlatformAdmin();
                qw.eq(AssessFill::getFillStatus, "SUBMITTED");
            }
        } else if ("done".equalsIgnoreCase(listTab)) {
            qw.in(AssessFill::getFillStatus, "SUBMITTED", "APPROVED");
        } else if ("pending".equalsIgnoreCase(listTab)) {
            qw.in(AssessFill::getFillStatus, "DRAFT", "REJECTED");
        }
        if (CurrentUserRoles.isDeptAdmin() && !CurrentUserRoles.isPlatformAdmin()) {
            Long userId = CurrentUserUtil.getUserIdOrNull();
            if (userId != null) {
                List<Long> taskIds = assessTaskMapper.selectList(new LambdaQueryWrapper<AssessTask>()
                                .eq(AssessTask::getAssigneeId, userId))
                        .stream().map(AssessTask::getId).collect(Collectors.toList());
                if (taskIds.isEmpty()) {
                    qw.eq(AssessFill::getId, -1L);
                } else {
                    qw.in(AssessFill::getTaskId, taskIds);
                }
            }
        }
    }

    private void assertDeptAdmin() {
        if (!CurrentUserRoles.isDeptAdmin()) {
            throw new BusinessException("请使用部门管理员账号登录进行填报");
        }
    }

    private void assertPlatformAdmin() {
        if (!CurrentUserRoles.isPlatformAdmin()) {
            throw new BusinessException("仅平台管理员可执行审批操作");
        }
    }

    private void assertPeriodActive(Long periodId) {
        if (periodId == null) {
            return;
        }
        AssessPeriod period = assessPeriodMapper.selectById(periodId);
        if (period != null && "PAUSED".equals(period.getStatus())) {
            throw new BusinessException("考核任务已暂停，无法填报");
        }
    }

    private boolean canEdit(AssessFill fill) {
        return "DRAFT".equals(fill.getFillStatus()) || "REJECTED".equals(fill.getFillStatus());
    }

    private AssessFill getFill(Long id) {
        AssessFill fill = assessFillMapper.selectById(id);
        if (fill == null) {
            throw new BusinessException("填报记录不存在");
        }
        return fill;
    }

    private void initDetailsFromPeriodItems(AssessFill fill) {
        List<AssessPeriodItem> items = assessPeriodItemMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodItem>()
                        .eq(AssessPeriodItem::getPeriodId, fill.getPeriodId())
                        .orderByAsc(AssessPeriodItem::getSortOrder));
        if (items.isEmpty()) {
            return;
        }
        for (AssessPeriodItem item : items) {
            AssessFillDetail detail = new AssessFillDetail();
            detail.setFillId(fill.getId());
            String dataSourceType = StringUtils.hasText(item.getDataSourceType()) ? item.getDataSourceType() : "MANUAL";
            detail.setIndicatorType("SYSTEM".equals(dataSourceType) ? "A" : "B");
            if (item.getL2Id() != null) {
                detail.setIndicatorId(item.getL2Id());
                AssessIndicatorL2 l2 = assessIndicatorL2Mapper.selectById(item.getL2Id());
                if (l2 != null && "SYSTEM".equals(l2.getReportTemplate())) {
                    detail.setIndicatorType("A");
                }
            } else if ("CUSTOM".equals(item.getItemType()) && item.getId() != null) {
                detail.setIndicatorId(item.getId());
            }
            if ("A".equals(detail.getIndicatorType())) {
                detail.setAutoValue(BigDecimal.ZERO);
            }
            detail.setScore(null);
            detail.setFillValue(null);
            assessFillDetailMapper.insert(detail);
        }
    }

    private void recalcTotalScore(Long fillId) {
        List<AssessFillDetail> details = assessFillDetailMapper.selectList(
                new LambdaQueryWrapper<AssessFillDetail>().eq(AssessFillDetail::getFillId, fillId));
        BigDecimal total = details.stream()
                .map(d -> d.getScore() != null ? d.getScore() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        AssessFill fill = getFill(fillId);
        fill.setTotalScore(total);
        assessFillMapper.updateById(fill);
    }

    private String generateFillCode(Long taskId) {
        return "FILL" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"))
                + "_T" + (taskId != null ? taskId : System.nanoTime());
    }

    private List<AssessFillVO> toVoList(List<AssessFill> records, boolean withDetails) {
        if (records == null || records.isEmpty()) {
            return new ArrayList<>();
        }
        Map<Long, LocalDateTime> recordAtMap = loadLatestRecordAtMap(
                records.stream().map(AssessFill::getId).collect(Collectors.toList()));
        return records.stream()
                .map(f -> toVo(f, withDetails, recordAtMap))
                .collect(Collectors.toList());
    }

    private AssessFillVO toVo(AssessFill fill, boolean withDetails) {
        Map<Long, LocalDateTime> recordAtMap = loadLatestRecordAtMap(Collections.singletonList(fill.getId()));
        return toVo(fill, withDetails, recordAtMap);
    }

    private AssessFillVO toVo(AssessFill fill, boolean withDetails, Map<Long, LocalDateTime> recordAtMap) {
        AssessFillVO vo = new AssessFillVO();
        vo.setId(fill.getId());
        vo.setFillCode(fill.getFillCode());
        vo.setTaskId(fill.getTaskId());
        vo.setPeriodId(fill.getPeriodId());
        vo.setEvalType(fill.getEvalType());
        vo.setSubjectId(fill.getSubjectId());
        vo.setFillStatus(fill.getFillStatus());
        vo.setTotalScore(fill.getTotalScore());
        vo.setRankNo(fill.getRankNo());
        vo.setSubmitterId(fill.getSubmitterId());
        vo.setSubmittedAt(fill.getSubmittedAt());
        vo.setRemark(fill.getRemark());
        vo.setFillerName(fill.getFillerName());
        vo.setFillerPhone(fill.getFillerPhone());
        vo.setDraftSaved(fill.getDraftSaved() != null && fill.getDraftSaved() == 1);
        vo.setCreatedAt(fill.getCreatedAt());
        vo.setUpdatedAt(fill.getUpdatedAt());
        vo.setRecordUpdatedAt(resolveRecordUpdatedAt(fill, recordAtMap));

        AssessTask task = assessTaskMapper.selectById(fill.getTaskId());
        if (task != null) {
            vo.setTaskCode(task.getTaskCode());
            vo.setSubjectName(resolveSubjectName(task));
            vo.setTargetName(resolveTargetName(task));
        } else {
            vo.setSubjectName(assessPeriodScopeService.resolveSubjectOrgName(fill.getPeriodId()));
        }
        AssessPeriod period = assessPeriodMapper.selectById(fill.getPeriodId());
        if (period != null) {
            vo.setPeriodName(period.getPeriodName());
            vo.setPeriodType(period.getPeriodType());
            vo.setPeriodTypeName(PERIOD_TYPE_NAMES.getOrDefault(period.getPeriodType(), period.getPeriodType()));
            vo.setAssessCategory(period.getAssessCategory());
            vo.setStartDate(period.getStartDate());
            vo.setEndDate(period.getEndDate());
            vo.setDescription(period.getRemark());
        }
        if (withDetails) {
            vo.setDetails(loadDetailVos(fill.getId()));
            vo.setAuditHistory(loadRecordHistory(fill));
        }
        return vo;
    }

    private AssessTaskBriefVO toTaskBrief(AssessTask task, Map<Long, String> periodNames) {
        AssessTaskBriefVO vo = new AssessTaskBriefVO();
        vo.setId(task.getId());
        vo.setTaskCode(task.getTaskCode());
        vo.setPeriodId(task.getPeriodId());
        vo.setPeriodName(periodNames.getOrDefault(task.getPeriodId(), ""));
        vo.setEvalType(task.getEvalType());
        vo.setSubjectId(task.getSubjectId());
        vo.setSubjectName(resolveSubjectName(task));
        vo.setTaskStatus(task.getTaskStatus());
        vo.setDueDate(task.getDueDate());
        vo.setHasFill(false);
        return vo;
    }

    private String resolveSubjectName(AssessTask task) {
        String fromScope = assessPeriodScopeService.resolveSubjectOrgName(task.getPeriodId());
        if (StringUtils.hasText(fromScope)) {
            return fromScope;
        }
        if (task.getAssigneeId() != null) {
            SysUser user = sysUserMapper.selectById(task.getAssigneeId());
            return UserOrgDisplayUtil.resolveOrgName(user, sysOrgMapper);
        }
        return "";
    }

    private String resolveTargetName(AssessTask task) {
        if (task.getAssigneeId() == null) {
            return "";
        }
        SysUser user = sysUserMapper.selectById(task.getAssigneeId());
        if (user == null) {
            return "";
        }
        return user.getRealName() + "（" + user.getUsername() + "）";
    }

    private List<AssessFillDetailVO> loadDetailVos(Long fillId) {
        AssessFill fill = getFill(fillId);
        Map<Long, AssessPeriodItem> itemByL2 = loadPeriodItemMap(fill.getPeriodId());
        List<AssessFillDetail> details = assessFillDetailMapper.selectList(
                new LambdaQueryWrapper<AssessFillDetail>().eq(AssessFillDetail::getFillId, fillId));
        if (details.isEmpty()) {
            return new ArrayList<>();
        }
        Map<Long, List<AssessFillAttachment>> attMap = assessFillAttachmentMapper.selectList(
                new LambdaQueryWrapper<AssessFillAttachment>().eq(AssessFillAttachment::getFillId, fillId))
                .stream().collect(Collectors.groupingBy(a -> a.getFillDetailId() != null ? a.getFillDetailId() : 0L));
        List<Long> indicatorIds = details.stream()
                .map(AssessFillDetail::getIndicatorId)
                .filter(Objects::nonNull)
                .distinct()
                .collect(Collectors.toList());
        Map<Long, AssessIndicatorL2> l2Map = indicatorIds.isEmpty()
                ? Collections.emptyMap()
                : assessIndicatorL2Mapper.selectBatchIds(indicatorIds).stream()
                .collect(Collectors.toMap(AssessIndicatorL2::getId, i -> i, (a, b) -> a));
        List<AssessFillDetailVO> list = new ArrayList<>();
        for (AssessFillDetail d : details) {
            AssessFillDetailVO vo = new AssessFillDetailVO();
            vo.setId(d.getId());
            vo.setFillId(d.getFillId());
            vo.setIndicatorId(d.getIndicatorId());
            vo.setIndicatorType(d.getIndicatorType());
            vo.setFillValue(d.getFillValue());
            vo.setScore(d.getScore());
            vo.setManualRemark(d.getManualRemark());
            AssessPeriodItem pi = d.getIndicatorId() != null ? itemByL2.get(d.getIndicatorId()) : null;
            if (pi != null) {
                vo.setPeriodItemId(pi.getId());
                vo.setAssessContent(StringUtils.hasText(pi.getAssessContent()) ? pi.getAssessContent()
                        : (pi.getCustomContent() != null ? pi.getCustomContent() : pi.getIndicatorName()));
                vo.setEvaluationStandard(StringUtils.hasText(pi.getEvaluationStandard()) ? pi.getEvaluationStandard()
                        : pi.getScoringStandard());
                vo.setScoreWeight(pi.getScoreWeight());
                vo.setAllowAttachment(pi.getAllowAttachment());
                vo.setDataSourceType(pi.getDataSourceType());
                vo.setDatasourceId(pi.getDatasourceId());
                vo.setDbCatalog(pi.getDbCatalog());
                vo.setDbSchema(pi.getDbSchema());
                vo.setQuerySql(pi.getQuerySql());
                vo.setIndicatorName(pi.getIndicatorName());
                vo.setIndicatorCode(pi.getIndicatorCode());
                if (!StringUtils.hasText(vo.getIndicatorName()) && StringUtils.hasText(vo.getIndicatorCode())) {
                    vo.setIndicatorName(vo.getIndicatorCode());
                }
            }
            AssessIndicatorL2 l2 = l2Map.get(d.getIndicatorId());
            if (l2 != null) {
                if (!StringUtils.hasText(vo.getIndicatorName())) {
                    vo.setIndicatorName(l2.getIndicatorName());
                }
                if (!StringUtils.hasText(vo.getIndicatorCode())) {
                    vo.setIndicatorCode(l2.getIndicatorCode());
                }
            }
            for (AssessFillAttachment att : attMap.getOrDefault(d.getId(), Collections.emptyList())) {
                vo.getAttachments().add(toAttDto(att));
            }
            list.add(vo);
        }
        return list;
    }

    private Map<Long, AssessPeriodItem> loadPeriodItemMap(Long periodId) {
        Map<Long, AssessPeriodItem> map = new LinkedHashMap<>();
        for (AssessPeriodItem item : assessPeriodItemMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodItem>()
                        .eq(AssessPeriodItem::getPeriodId, periodId)
                        .orderByAsc(AssessPeriodItem::getSortOrder))) {
            if (item.getL2Id() != null) {
                map.put(item.getL2Id(), item);
            } else if ("CUSTOM".equals(item.getItemType()) && item.getId() != null) {
                map.put(item.getId(), item);
            }
        }
        return map;
    }

    private AssessPeriodItem findPeriodItem(Long periodId, AssessFillDetail detail) {
        if (detail.getIndicatorId() == null) {
            return null;
        }
        return loadPeriodItemMap(periodId).get(detail.getIndicatorId());
    }

    private BigDecimal resolveMaxScore(AssessFillDetail detail, Map<Long, AssessPeriodItem> itemByL2) {
        if (detail.getIndicatorId() == null) {
            return null;
        }
        AssessPeriodItem pi = itemByL2.get(detail.getIndicatorId());
        return pi != null ? pi.getScoreWeight() : null;
    }

    private void validateScore(BigDecimal score, BigDecimal maxScore) {
        if (score == null || maxScore == null) {
            return;
        }
        if (score.compareTo(BigDecimal.ZERO) < 0) {
            throw new BusinessException("得分不能为负数");
        }
        if (score.compareTo(maxScore) > 0) {
            throw new BusinessException("得分不能高于分值 " + maxScore.stripTrailingZeros().toPlainString());
        }
    }

    private void validateContactPhone(String phone) {
        if (!StringUtils.hasText(phone)) {
            return;
        }
        if (!phone.matches("\\d{11}")) {
            throw new BusinessException("联系方式须为11位数字");
        }
    }

    private AssessFillAttachmentDTO toAttDto(AssessFillAttachment att) {
        AssessFillAttachmentDTO dto = new AssessFillAttachmentDTO();
        dto.setId(att.getId());
        dto.setFillId(att.getFillId());
        dto.setFillDetailId(att.getFillDetailId());
        dto.setFileName(att.getFileName());
        dto.setFileUrl("/api/files/" + att.getFilePath());
        dto.setFileSize(att.getFileSize());
        return dto;
    }

    private void touchFillUpdated(Long fillId) {
        AssessFill patch = new AssessFill();
        patch.setId(fillId);
        assessFillMapper.updateById(patch);
    }

    private Map<Long, LocalDateTime> loadLatestRecordAtMap(List<Long> fillIds) {
        if (fillIds == null || fillIds.isEmpty()) {
            return Collections.emptyMap();
        }
        List<AssessAudit> audits = assessAuditMapper.selectList(
                new LambdaQueryWrapper<AssessAudit>().in(AssessAudit::getFillId, fillIds));
        Map<Long, LocalDateTime> map = new HashMap<>();
        for (AssessAudit audit : audits) {
            if (audit.getFillId() == null || audit.getAuditedAt() == null) {
                continue;
            }
            map.merge(audit.getFillId(), audit.getAuditedAt(),
                    (a, b) -> a.isAfter(b) ? a : b);
        }
        return map;
    }

    private LocalDateTime resolveRecordUpdatedAt(AssessFill fill, Map<Long, LocalDateTime> recordAtMap) {
        LocalDateTime fromAudit = recordAtMap.get(fill.getId());
        if (fromAudit != null) {
            return fromAudit;
        }
        if (fill.getSubmittedAt() != null) {
            return fill.getSubmittedAt();
        }
        return fill.getUpdatedAt();
    }

    private List<AssessAuditVO> loadRecordHistory(AssessFill fill) {
        List<AssessAudit> audits = assessAuditMapper.selectList(
                new LambdaQueryWrapper<AssessAudit>()
                        .eq(AssessAudit::getFillId, fill.getId())
                        .orderByAsc(AssessAudit::getAuditedAt)
                        .orderByAsc(AssessAudit::getId));
        List<AssessAuditVO> list = new ArrayList<>();
        boolean hasSubmitRecord = false;
        for (AssessAudit audit : audits) {
            if ("SUBMITTED".equals(audit.getAuditStatus())) {
                hasSubmitRecord = true;
            }
            list.add(toAuditVo(audit));
        }
        if (!hasSubmitRecord && fill.getSubmittedAt() != null) {
            list.add(buildLegacyFillRecord(fill));
        }
        list.sort(Comparator.comparing(AssessAuditVO::getAuditedAt, Comparator.nullsLast(Comparator.naturalOrder()))
                .thenComparing(vo -> vo.getId() != null ? vo.getId() : 0L));
        return list;
    }

    private void insertFillSubmitRecord(AssessFill fill, LocalDateTime submittedAt) {
        AssessAudit record = new AssessAudit();
        record.setFillId(fill.getId());
        record.setAuditStatus("SUBMITTED");
        record.setAuditOpinion(fill.getRemark());
        record.setAuditorId(fill.getSubmitterId() != null
                ? fill.getSubmitterId() : CurrentUserUtil.getUserIdOrDefault(DEMO_DEPT_USER_ID));
        record.setAuditorName(StringUtils.hasText(fill.getFillerName()) ? fill.getFillerName().trim() : null);
        record.setAuditorPhone(StringUtils.hasText(fill.getFillerPhone()) ? fill.getFillerPhone().trim() : null);
        if (!StringUtils.hasText(record.getAuditorName()) && record.getAuditorId() != null) {
            SysUser user = sysUserMapper.selectById(record.getAuditorId());
            if (user != null) {
                if (!StringUtils.hasText(record.getAuditorName())) {
                    record.setAuditorName(user.getRealName());
                }
                if (!StringUtils.hasText(record.getAuditorPhone())) {
                    record.setAuditorPhone(user.getPhone());
                }
            }
        }
        record.setAuditedAt(submittedAt);
        assessAuditMapper.insert(record);
    }

    private AssessAuditVO buildLegacyFillRecord(AssessFill fill) {
        AssessAuditVO fillVo = new AssessAuditVO();
        fillVo.setFillId(fill.getId());
        fillVo.setRecordType("FILL");
        fillVo.setAuditStatus("SUBMITTED");
        fillVo.setAuditedAt(fill.getSubmittedAt());
        fillVo.setAuditOpinion(fill.getRemark());
        if (StringUtils.hasText(fill.getFillerName())) {
            fillVo.setAuditorName(fill.getFillerName());
            fillVo.setAuditorPhone(fill.getFillerPhone());
        } else if (fill.getSubmitterId() != null) {
            SysUser user = sysUserMapper.selectById(fill.getSubmitterId());
            if (user != null) {
                fillVo.setAuditorName(user.getRealName());
                fillVo.setAuditorPhone(user.getPhone());
            }
        }
        return fillVo;
    }

    private AssessAuditVO toAuditVo(AssessAudit audit) {
        AssessAuditVO vo = new AssessAuditVO();
        vo.setId(audit.getId());
        vo.setFillId(audit.getFillId());
        vo.setRecordType("SUBMITTED".equals(audit.getAuditStatus()) ? "FILL" : "AUDIT");
        vo.setAuditStatus(audit.getAuditStatus());
        vo.setAuditOpinion(audit.getAuditOpinion());
        vo.setRejectReason(audit.getRejectReason());
        vo.setAuditorId(audit.getAuditorId());
        vo.setAuditedAt(audit.getAuditedAt());
        if (StringUtils.hasText(audit.getAuditorName())) {
            vo.setAuditorName(audit.getAuditorName());
            vo.setAuditorPhone(audit.getAuditorPhone());
        } else if (audit.getAuditorId() != null) {
            SysUser user = sysUserMapper.selectById(audit.getAuditorId());
            if (user != null) {
                vo.setAuditorName(user.getRealName());
                vo.setAuditorPhone(user.getPhone());
            }
        }
        return vo;
    }

    private Map<Long, String> loadPeriodNames(List<AssessTask> tasks) {
        List<Long> ids = tasks.stream().map(AssessTask::getPeriodId).distinct().collect(Collectors.toList());
        if (ids.isEmpty()) {
            return Collections.emptyMap();
        }
        return assessPeriodMapper.selectBatchIds(ids).stream()
                .collect(Collectors.toMap(AssessPeriod::getId, AssessPeriod::getPeriodName, (a, b) -> a));
    }
}
