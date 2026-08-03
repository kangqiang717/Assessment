package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.*;
import com.assessment.entity.AssessIndicatorL2;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.AssessPeriodAttachment;
import com.assessment.entity.AssessPeriodItem;
import com.assessment.entity.AssessFill;
import com.assessment.entity.AssessTask;
import com.assessment.mapper.*;
import com.assessment.util.AssessCodeUtil;
import com.assessment.util.AssessPhaseUtil;
import com.assessment.util.ExcelUtil;
import com.assessment.util.FileStorageUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.UUID;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class AssessTaskManageService {

    private static final String[] EXPORT_HEADERS = {
            "考核代码", "考核名称", "周期类型", "开始时间", "结束时间", "考核阶段", "总分", "状态", "考核说明"
    };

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

    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessTaskMapper assessTaskMapper;
    private final AssessFillMapper assessFillMapper;
    private final AssessPeriodItemMapper assessPeriodItemMapper;
    private final AssessPeriodAttachmentMapper assessPeriodAttachmentMapper;
    private final AssessIndicatorL2Mapper assessIndicatorL2Mapper;
    private final FileStorageUtil fileStorageUtil;
    private final AssessPeriodScopeService assessPeriodScopeService;
    private final AssessTaskDispatchService assessTaskDispatchService;

    public AssessTaskManageService(AssessPeriodMapper assessPeriodMapper,
                                   AssessTaskMapper assessTaskMapper,
                                   AssessFillMapper assessFillMapper,
                                   AssessPeriodItemMapper assessPeriodItemMapper,
                                   AssessPeriodAttachmentMapper assessPeriodAttachmentMapper,
                                   AssessIndicatorL2Mapper assessIndicatorL2Mapper,
                                   FileStorageUtil fileStorageUtil,
                                   AssessPeriodScopeService assessPeriodScopeService,
                                   AssessTaskDispatchService assessTaskDispatchService) {
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessTaskMapper = assessTaskMapper;
        this.assessFillMapper = assessFillMapper;
        this.assessPeriodItemMapper = assessPeriodItemMapper;
        this.assessPeriodAttachmentMapper = assessPeriodAttachmentMapper;
        this.assessIndicatorL2Mapper = assessIndicatorL2Mapper;
        this.fileStorageUtil = fileStorageUtil;
        this.assessPeriodScopeService = assessPeriodScopeService;
        this.assessTaskDispatchService = assessTaskDispatchService;
    }

    public Page<AssessTaskVO> page(long page, long size, String taskName, String assessCategory) {
        LambdaQueryWrapper<AssessPeriod> qw = baseQuery();
        if (StringUtils.hasText(taskName)) {
            qw.like(AssessPeriod::getPeriodName, taskName);
        }
        if (StringUtils.hasText(assessCategory)) {
            qw.eq(AssessPeriod::getAssessCategory, assessCategory.trim());
        }
        Page<AssessPeriod> raw = assessPeriodMapper.selectPage(new Page<>(page, size), qw);
        Page<AssessTaskVO> voPage = new Page<>(page, size, raw.getTotal());
        voPage.setRecords(raw.getRecords().stream().map(p -> toVo(p, false)).collect(Collectors.toList()));
        return voPage;
    }

    public List<AssessTaskVO> listAll(String taskName) {
        LambdaQueryWrapper<AssessPeriod> qw = baseQuery();
        if (StringUtils.hasText(taskName)) {
            qw.like(AssessPeriod::getPeriodName, taskName);
        }
        return assessPeriodMapper.selectList(qw).stream().map(p -> toVo(p, false)).collect(Collectors.toList());
    }

    public AssessTaskVO getVo(Long id) {
        return toVo(getPeriod(id), true);
    }

    @Transactional
    public AssessTaskVO create(AssessTaskSaveRequest request) {
        AssessPeriod period = toEntity(request);
        validate(period, request);
        if (!StringUtils.hasText(period.getPeriodCode())) {
            period.setPeriodCode(AssessCodeUtil.generateAssessTaskCode(
                    period.getPeriodType(), LocalDate.now(), LocalDateTime.now(),
                    assessPeriodMapper, assessTaskMapper));
        }
        checkCodeUnique(period.getPeriodCode(), null);
        period.setIsTemplate(0);
        applyDefaults(period, request);
        assessPeriodMapper.insert(period);
        saveItems(period.getId(), request);
        return getVo(period.getId());
    }

    @Transactional
    public AssessTaskVO update(Long id, AssessTaskSaveRequest request) {
        AssessPeriod existing = getPeriod(id);
        if (existing.getIsTemplate() != null && existing.getIsTemplate() == 1) {
            throw new BusinessException("周期模板请至「评价周期」菜单维护");
        }
        if (!"PENDING".equals(existing.getStatus())) {
            throw new BusinessException("已开启的考核任务不可编辑");
        }
        AssessPeriod period = toEntity(request);
        validate(period, request);
        checkCodeUnique(period.getPeriodCode(), id);
        period.setId(id);
        period.setIsTemplate(0);
        applyDefaults(period, request);
        assessPeriodMapper.updateById(period);
        assessPeriodItemMapper.delete(new LambdaQueryWrapper<AssessPeriodItem>()
                .eq(AssessPeriodItem::getPeriodId, id));
        saveItems(id, request);
        return getVo(id);
    }

    public void delete(Long id) {
        AssessPeriod period = getPeriod(id);
        if (period.getIsTemplate() != null && period.getIsTemplate() == 1) {
            throw new BusinessException("不能删除周期模板");
        }
        assessFillMapper.delete(new LambdaQueryWrapper<AssessFill>()
                .eq(AssessFill::getPeriodId, id));
        assessTaskMapper.delete(new LambdaQueryWrapper<AssessTask>()
                .eq(AssessTask::getPeriodId, id));
        assessPeriodItemMapper.delete(new LambdaQueryWrapper<AssessPeriodItem>()
                .eq(AssessPeriodItem::getPeriodId, id));
        assessPeriodAttachmentMapper.delete(new LambdaQueryWrapper<AssessPeriodAttachment>()
                .eq(AssessPeriodAttachment::getPeriodId, id));
        assessPeriodScopeService.deleteByPeriodId(id);
        assessPeriodMapper.deleteById(id);
    }

    @Transactional
    public void batchDelete(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return;
        }
        for (Long id : ids) {
            delete(id);
        }
    }

    @Transactional
    public void batchPause(List<Long> ids) {
        if (ids == null) {
            return;
        }
        for (Long id : ids) {
            pause(id);
        }
    }

    @Transactional
    public void batchStart(List<Long> ids) {
        if (ids == null) {
            return;
        }
        for (Long id : ids) {
            start(id);
        }
    }

    public void exportExcel(HttpServletResponse response, String taskName) throws Exception {
        List<AssessTaskVO> list = listAll(taskName);
        List<String[]> rows = new ArrayList<>();
        for (AssessTaskVO vo : list) {
            rows.add(new String[]{
                    str(vo.getTaskCode()),
                    str(vo.getTaskName()),
                    str(vo.getPeriodTypeName()),
                    str(vo.getStartDate()),
                    str(vo.getEndDate()),
                    str(vo.getAssessPhaseName()),
                    str(vo.getTotalScore()),
                    str(vo.getStatus()),
                    str(vo.getDescription())
            });
        }
        ExcelUtil.writeXlsx(response, "考核任务.xlsx", EXPORT_HEADERS, rows);
    }

    @Transactional
    public AssessPeriodAttachmentDTO uploadAttachment(Long periodId, MultipartFile file) throws Exception {
        getPeriod(periodId);
        String path = fileStorageUtil.store(file, "period/" + periodId);
        AssessPeriodAttachment att = new AssessPeriodAttachment();
        att.setPeriodId(periodId);
        att.setFileName(file.getOriginalFilename());
        att.setFilePath(path);
        att.setFileSize(file.getSize());
        att.setFileType(FileStorageUtil.resolveStoredFileType(file));
        att.setUploadedBy(2L);
        assessPeriodAttachmentMapper.insert(att);
        return toAttDto(att);
    }

    public void deleteAttachment(Long periodId, Long attachmentId) {
        AssessPeriodAttachment att = assessPeriodAttachmentMapper.selectById(attachmentId);
        if (att == null || !periodId.equals(att.getPeriodId())) {
            throw new BusinessException("附件不存在");
        }
        assessPeriodAttachmentMapper.deleteById(attachmentId);
    }

    @Transactional
    public void pause(Long id) {
        AssessPeriod period = getPeriod(id);
        if ("PAUSED".equals(period.getStatus())) {
            return;
        }
        if ("CLOSED".equals(period.getStatus())) {
            throw new BusinessException("已结束的考核不能暂停");
        }
        period.setStatus("PAUSED");
        assessPeriodMapper.updateById(period);
        syncDispatchedTaskStatus(id, "PAUSED");
    }

    @Transactional
    public void start(Long id) {
        AssessPeriod period = getPeriod(id);
        if ("CLOSED".equals(period.getStatus())) {
            throw new BusinessException("已结束的考核不能开启");
        }
        if ("ACTIVE".equals(period.getStatus())) {
            return;
        }
        if (!"PENDING".equals(period.getStatus()) && !"PAUSED".equals(period.getStatus())) {
            throw new BusinessException("当前状态不可开启");
        }
        if (!assessPeriodScopeService.isConfigured(id)) {
            throw new BusinessException("该考核任务还未\"配置\"，请\"配置\"后再启动！");
        }
        LocalDate today = LocalDate.now();
        if (period.getEndDate() != null && today.isAfter(period.getEndDate())) {
            period.setStatus("CLOSED");
        } else {
            period.setStatus("ACTIVE");
        }
        assessPeriodMapper.updateById(period);
        if ("ACTIVE".equals(period.getStatus())) {
            assessTaskDispatchService.dispatchOnStart(id);
            restoreDispatchedTaskStatus(id);
        }
    }

    /** @deprecated 使用 start */
    @Transactional
    public void resume(Long id) {
        start(id);
    }

    private void syncDispatchedTaskStatus(Long periodId, String taskStatus) {
        List<AssessTask> tasks = assessTaskMapper.selectList(new LambdaQueryWrapper<AssessTask>()
                .eq(AssessTask::getPeriodId, periodId));
        for (AssessTask task : tasks) {
            if ("COMPLETED".equals(task.getTaskStatus()) || "CANCELLED".equals(task.getTaskStatus())) {
                continue;
            }
            task.setTaskStatus(taskStatus);
            assessTaskMapper.updateById(task);
        }
    }

    private void restoreDispatchedTaskStatus(Long periodId) {
        List<AssessTask> tasks = assessTaskMapper.selectList(new LambdaQueryWrapper<AssessTask>()
                .eq(AssessTask::getPeriodId, periodId));
        for (AssessTask task : tasks) {
            if ("COMPLETED".equals(task.getTaskStatus()) || "CANCELLED".equals(task.getTaskStatus())) {
                continue;
            }
            long fillCount = assessFillMapper.selectCount(new LambdaQueryWrapper<AssessFill>()
                    .eq(AssessFill::getTaskId, task.getId()));
            task.setTaskStatus(fillCount > 0 ? "IN_PROGRESS" : "PENDING");
            assessTaskMapper.updateById(task);
        }
    }

    private void saveItems(Long periodId, AssessTaskSaveRequest request) {
        if (request.getItems() == null || request.getItems().isEmpty()) {
            return;
        }
        int sort = 0;
        for (AssessPeriodItemDTO dto : request.getItems()) {
            AssessPeriodItem item = new AssessPeriodItem();
            item.setPeriodId(periodId);
            item.setItemType(dto.getItemType());
            item.setL1Id(dto.getL1Id());
            item.setL2Id(dto.getL2Id());
            item.setIndicatorCode(dto.getIndicatorCode());
            item.setIndicatorName(dto.getIndicatorName());
            item.setDataSourceType(StringUtils.hasText(dto.getDataSourceType()) ? dto.getDataSourceType() : "MANUAL");
            item.setDatasourceId(dto.getDatasourceId());
            item.setDbCatalog(dto.getDbCatalog());
            item.setDbSchema(dto.getDbSchema());
            item.setDbTableName(dto.getDbTableName());
            item.setQuerySql(dto.getQuerySql());
            item.setAssessContent(dto.getAssessContent());
            item.setEvaluationStandard(dto.getEvaluationStandard());
            item.setCustomContent(dto.getCustomContent());
            item.setScoringStandard(dto.getScoringStandard());
            item.setScoreWeight(dto.getScoreWeight() == null ? BigDecimal.ZERO : dto.getScoreWeight());
            item.setScoreRatio(dto.getScoreRatio());
            item.setAllowAttachment(dto.getAllowAttachment() != null ? dto.getAllowAttachment() : 0);
            item.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : sort++);
            if ("CUSTOM".equals(dto.getItemType())) {
                if (!StringUtils.hasText(item.getIndicatorCode())) {
                    String uuid = UUID.randomUUID().toString();
                    item.setIndicatorCode(uuid);
                    item.setIndicatorName(uuid);
                } else if (!StringUtils.hasText(item.getIndicatorName())) {
                    item.setIndicatorName(item.getIndicatorCode());
                }
            }
            if ("INDICATOR".equals(dto.getItemType()) && dto.getL2Id() != null) {
                AssessIndicatorL2 l2 = assessIndicatorL2Mapper.selectById(dto.getL2Id());
                if (l2 != null) {
                    item.setIndicatorCode(l2.getIndicatorCode());
                    item.setIndicatorName(l2.getIndicatorName());
                    item.setL1Id(l2.getL1Id());
                    if (!StringUtils.hasText(item.getAssessContent())) {
                        item.setAssessContent(l2.getAssessCriteria());
                    }
                    if (!StringUtils.hasText(item.getEvaluationStandard())) {
                        item.setEvaluationStandard(l2.getScoringStandard());
                    }
                    if (!StringUtils.hasText(dto.getDataSourceType())) {
                        item.setDataSourceType(isSystemTemplate(l2.getReportTemplate()) ? "SYSTEM" : "MANUAL");
                    }
                }
            }
            assessPeriodItemMapper.insert(item);
        }
    }

    private static boolean isSystemTemplate(String reportTemplate) {
        return "SYSTEM".equals(reportTemplate) || "DATA_COUNT".equals(reportTemplate)
                || "PERCENT_SCORE".equals(reportTemplate);
    }

    private void applyDefaults(AssessPeriod period, AssessTaskSaveRequest request) {
        if (!StringUtils.hasText(period.getStatus())) {
            period.setStatus("PENDING");
        }
        if (request.getCycleTemplateId() != null) {
            AssessPeriod template = assessPeriodMapper.selectById(request.getCycleTemplateId());
            if (template != null && template.getIsTemplate() != null && template.getIsTemplate() == 1) {
                period.setCycleTemplateId(template.getId());
                if (!StringUtils.hasText(period.getPeriodType())) {
                    period.setPeriodType(template.getPeriodType());
                }
            }
        }
        if (!StringUtils.hasText(period.getPeriodType())) {
            period.setPeriodType("HALF_YEAR");
        }
        period.setContentMode(StringUtils.hasText(request.getContentMode()) ? request.getContentMode() : "INDICATOR");
        period.setTotalScore(request.getTotalScore() != null ? request.getTotalScore() : new BigDecimal("100"));
    }

    private LambdaQueryWrapper<AssessPeriod> baseQuery() {
        return new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getIsTemplate, 0)
                .orderByDesc(AssessPeriod::getCreatedAt)
                .orderByDesc(AssessPeriod::getId);
    }

    private AssessPeriod getPeriod(Long id) {
        AssessPeriod period = assessPeriodMapper.selectById(id);
        if (period == null) {
            throw new BusinessException("考核任务不存在");
        }
        return period;
    }

    private AssessTaskVO toVo(AssessPeriod period, boolean detail) {
        AssessTaskVO vo = new AssessTaskVO();
        vo.setId(period.getId());
        vo.setTaskCode(period.getPeriodCode());
        vo.setTaskName(period.getPeriodName());
        vo.setCycleTemplateId(period.getCycleTemplateId());
        vo.setPeriodType(period.getPeriodType());
        vo.setAssessCategory(period.getAssessCategory());
        vo.setPeriodTypeName(PERIOD_TYPE_NAMES.getOrDefault(period.getPeriodType(), period.getPeriodType()));
        if (period.getCycleTemplateId() != null) {
            AssessPeriod tpl = assessPeriodMapper.selectById(period.getCycleTemplateId());
            if (tpl != null) {
                vo.setCycleTemplateName(tpl.getPeriodName());
            }
        }
        vo.setStartDate(period.getStartDate());
        vo.setEndDate(period.getEndDate());
        vo.setDescription(period.getRemark());
        vo.setStatus(period.getStatus());
        vo.setContentMode(period.getContentMode());
        vo.setTotalScore(period.getTotalScore());
        vo.setAllowAttachment(period.getAllowAttachment());
        String phase = AssessPhaseUtil.resolvePhase(period);
        vo.setAssessPhase(phase);
        vo.setAssessPhaseName(AssessPhaseUtil.phaseName(phase));
        vo.setStatusName(AssessPhaseUtil.statusName(period.getStatus()));
        if (detail) {
            vo.setItems(loadItems(period.getId()));
            vo.setAttachments(loadAttachments(period.getId()));
            vo.setScopeSubjectNames(assessPeriodScopeService.listSubjectUserNames(period.getId()));
            vo.setScopeTargetNames(assessPeriodScopeService.listTargetUserNames(period.getId()));
        }
        return vo;
    }

    private List<AssessPeriodItemDTO> loadItems(Long periodId) {
        List<AssessPeriodItem> list = assessPeriodItemMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodItem>()
                        .eq(AssessPeriodItem::getPeriodId, periodId)
                        .orderByAsc(AssessPeriodItem::getSortOrder));
        List<AssessPeriodItemDTO> dtos = new ArrayList<>();
        for (AssessPeriodItem item : list) {
            AssessPeriodItemDTO dto = new AssessPeriodItemDTO();
            dto.setId(item.getId());
            dto.setItemType(item.getItemType());
            dto.setL1Id(item.getL1Id());
            dto.setL2Id(item.getL2Id());
            dto.setIndicatorCode(item.getIndicatorCode());
            dto.setIndicatorName(item.getIndicatorName());
            dto.setDataSourceType(item.getDataSourceType());
            dto.setDatasourceId(item.getDatasourceId());
            dto.setDbCatalog(item.getDbCatalog());
            dto.setDbSchema(item.getDbSchema());
            dto.setDbTableName(item.getDbTableName());
            dto.setQuerySql(item.getQuerySql());
            dto.setAssessContent(item.getAssessContent());
            dto.setEvaluationStandard(item.getEvaluationStandard());
            dto.setCustomContent(item.getCustomContent());
            dto.setScoringStandard(item.getScoringStandard());
            dto.setScoreWeight(item.getScoreWeight());
            dto.setScoreRatio(item.getScoreRatio());
            dto.setAllowAttachment(item.getAllowAttachment());
            dto.setSortOrder(item.getSortOrder());
            dtos.add(dto);
        }
        return dtos;
    }

    private List<AssessPeriodAttachmentDTO> loadAttachments(Long periodId) {
        return assessPeriodAttachmentMapper.selectList(
                new LambdaQueryWrapper<AssessPeriodAttachment>()
                        .eq(AssessPeriodAttachment::getPeriodId, periodId)
                        .orderByDesc(AssessPeriodAttachment::getCreatedAt))
                .stream().map(this::toAttDto).collect(Collectors.toList());
    }

    private AssessPeriodAttachmentDTO toAttDto(AssessPeriodAttachment att) {
        AssessPeriodAttachmentDTO dto = new AssessPeriodAttachmentDTO();
        dto.setId(att.getId());
        dto.setFileName(att.getFileName());
        dto.setFilePath(att.getFilePath());
        dto.setFileSize(att.getFileSize());
        dto.setFileType(att.getFileType());
        return dto;
    }

    private AssessPeriod toEntity(AssessTaskSaveRequest request) {
        AssessPeriod period = new AssessPeriod();
        period.setPeriodCode(request.getTaskCode());
        period.setPeriodName(request.getTaskName());
        period.setCycleTemplateId(request.getCycleTemplateId());
        period.setPeriodType(request.getPeriodType());
        period.setAssessCategory(request.getAssessCategory());
        period.setStartDate(request.getStartDate());
        period.setEndDate(request.getEndDate());
        period.setRemark(request.getDescription());
        period.setStatus(request.getStatus());
        period.setContentMode(request.getContentMode());
        period.setTotalScore(request.getTotalScore());
        period.setAllowAttachment(request.getAllowAttachment() != null ? request.getAllowAttachment() : 0);
        period.setAuditStartDate(null);
        return period;
    }

    private void validate(AssessPeriod period, AssessTaskSaveRequest request) {
        if (!StringUtils.hasText(period.getPeriodName())) {
            throw new BusinessException("考核名称不能为空");
        }
        if (period.getCycleTemplateId() == null && !StringUtils.hasText(period.getPeriodType())) {
            throw new BusinessException("请选择评价周期");
        }
        if (period.getStartDate() == null || period.getEndDate() == null) {
            throw new BusinessException("开始时间与结束时间不能为空");
        }
        if (period.getStartDate().isAfter(period.getEndDate())) {
            throw new BusinessException("开始时间不能晚于结束时间");
        }
        validateContentItems(request);
    }

    private void validateContentItems(AssessTaskSaveRequest request) {
        if (request.getItems() == null || request.getItems().isEmpty()) {
            return;
        }
        BigDecimal total = request.getTotalScore() != null ? request.getTotalScore() : new BigDecimal("100");
        BigDecimal sum = BigDecimal.ZERO;
        for (AssessPeriodItemDTO item : request.getItems()) {
            if (item.getScoreWeight() != null) {
                sum = sum.add(item.getScoreWeight());
            }
            if ("INDICATOR".equals(item.getItemType())) {
                if (!StringUtils.hasText(item.getAssessContent())) {
                    throw new BusinessException("考核内容不能为空");
                }
                if (!StringUtils.hasText(item.getEvaluationStandard())) {
                    throw new BusinessException("评价标准不能为空");
                }
            }
            if ("CUSTOM".equals(item.getItemType())) {
                if (!StringUtils.hasText(item.getCustomContent())) {
                    throw new BusinessException("自定义考核内容不能为空");
                }
            }
        }
        if (sum.setScale(2, RoundingMode.HALF_UP).compareTo(total.setScale(2, RoundingMode.HALF_UP)) != 0) {
            throw new BusinessException("考核内容分值合计须等于总分（当前合计 " + sum + "，总分 " + total + "）");
        }
    }

    private void checkCodeUnique(String code, Long excludeId) {
        LambdaQueryWrapper<AssessPeriod> qw = new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getPeriodCode, code);
        if (excludeId != null) {
            qw.ne(AssessPeriod::getId, excludeId);
        }
        if (assessPeriodMapper.selectCount(qw) > 0) {
            throw new BusinessException("考核代码已存在: " + code);
        }
    }

    private static String str(Object value) {
        return value == null ? "" : String.valueOf(value);
    }
}
