package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.AssessIndicatorL2VO;
import com.assessment.entity.AssessIndicatorL1;
import com.assessment.entity.AssessIndicatorL2;
import com.assessment.entity.AssessSubject;
import com.assessment.mapper.AssessIndicatorL1Mapper;
import com.assessment.mapper.AssessIndicatorL2Mapper;
import com.assessment.mapper.AssessSubjectMapper;
import com.assessment.util.ExcelUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class AssessIndicatorL2Service {

    private static final String[] EXPORT_HEADERS = {
            "指标代码", "一级指标", "二级指标", "考核对象", "指标版本", "指标分值",
            "填报模板", "状态", "考核指标", "评分标准", "排序", "备注"
    };

    private static final Map<String, String> TEMPLATE_NAMES = new HashMap<String, String>();

    static {
        TEMPLATE_NAMES.put("PERCENT_SCORE", "根据百分比打分");
        TEMPLATE_NAMES.put("DATA_COUNT", "根据数据量打分");
        TEMPLATE_NAMES.put("MANUAL", "人工打分");
    }

    private final AssessIndicatorL2Mapper assessIndicatorL2Mapper;
    private final AssessIndicatorL1Mapper assessIndicatorL1Mapper;
    private final AssessSubjectMapper assessSubjectMapper;

    public AssessIndicatorL2Service(AssessIndicatorL2Mapper assessIndicatorL2Mapper,
                                   AssessIndicatorL1Mapper assessIndicatorL1Mapper,
                                   AssessSubjectMapper assessSubjectMapper) {
        this.assessIndicatorL2Mapper = assessIndicatorL2Mapper;
        this.assessIndicatorL1Mapper = assessIndicatorL1Mapper;
        this.assessSubjectMapper = assessSubjectMapper;
    }

    public Page<AssessIndicatorL2VO> page(long page, long size, String indicatorName,
                                          Long l1Id, String subjectName) {
        Page<AssessIndicatorL2> raw = assessIndicatorL2Mapper.selectPage(
                new Page<>(page, size), buildQuery(indicatorName, l1Id, subjectName));
        Page<AssessIndicatorL2VO> voPage = new Page<>(page, size, raw.getTotal());
        voPage.setRecords(toVoList(raw.getRecords()));
        return voPage;
    }

    public List<AssessIndicatorL2VO> listAll(String indicatorName, Long l1Id, String subjectName) {
        return toVoList(assessIndicatorL2Mapper.selectList(buildQuery(indicatorName, l1Id, subjectName)));
    }

    public AssessIndicatorL2VO getVo(Long id) {
        AssessIndicatorL2 item = getById(id);
        return toVo(item);
    }

    public AssessIndicatorL2VO create(AssessIndicatorL2 item) {
        validate(item, null);
        applyDefaults(item);
        assessIndicatorL2Mapper.insert(item);
        return getVo(item.getId());
    }

    public AssessIndicatorL2VO update(Long id, AssessIndicatorL2 item) {
        AssessIndicatorL2 existing = getById(id);
        if (item.getSubjectId() == null) {
            item.setSubjectId(existing.getSubjectId());
        }
        validate(item, id);
        item.setId(id);
        assessIndicatorL2Mapper.updateById(item);
        return getVo(id);
    }

    public void delete(Long id) {
        getById(id);
        assessIndicatorL2Mapper.deleteById(id);
    }

    public void exportExcel(HttpServletResponse response, String indicatorName,
                            Long l1Id, String subjectName) throws Exception {
        List<AssessIndicatorL2VO> list = listAll(indicatorName, l1Id, subjectName);
        List<String[]> rows = new ArrayList<>();
        for (AssessIndicatorL2VO vo : list) {
            rows.add(new String[]{
                    str(vo.getIndicatorCode()),
                    str(vo.getL1IndicatorName()),
                    str(vo.getIndicatorName()),
                    str(vo.getSubjectName()),
                    str(vo.getVersionNo()),
                    vo.getScore() == null ? "0" : vo.getScore().toPlainString(),
                    str(vo.getReportTemplateName()),
                    vo.getStatus() != null && vo.getStatus() == 1 ? "启用" : "停用",
                    str(vo.getAssessCriteria()),
                    str(vo.getScoringStandard()),
                    String.valueOf(vo.getSortOrder() == null ? 0 : vo.getSortOrder()),
                    str(vo.getRemark())
            });
        }
        ExcelUtil.writeXlsx(response, "二级指标.xlsx", EXPORT_HEADERS, rows);
    }

    public static String templateName(String code) {
        if (!StringUtils.hasText(code)) {
            return "";
        }
        String name = TEMPLATE_NAMES.get(code);
        return name != null ? name : code;
    }

    private AssessIndicatorL2 getById(Long id) {
        AssessIndicatorL2 item = assessIndicatorL2Mapper.selectById(id);
        if (item == null) {
            throw new BusinessException("二级指标不存在");
        }
        return item;
    }

    private LambdaQueryWrapper<AssessIndicatorL2> buildQuery(String indicatorName, Long l1Id, String subjectName) {
        LambdaQueryWrapper<AssessIndicatorL2> qw = new LambdaQueryWrapper<AssessIndicatorL2>()
                .orderByAsc(AssessIndicatorL2::getSortOrder)
                .orderByAsc(AssessIndicatorL2::getId);
        if (l1Id != null) {
            qw.eq(AssessIndicatorL2::getL1Id, l1Id);
        }
        if (StringUtils.hasText(indicatorName)) {
            qw.and(w -> w.like(AssessIndicatorL2::getIndicatorName, indicatorName)
                    .or().like(AssessIndicatorL2::getIndicatorCode, indicatorName)
                    .or().like(AssessIndicatorL2::getAssessCriteria, indicatorName));
        }
        if (StringUtils.hasText(subjectName)) {
            List<Long> subjectIds = assessSubjectMapper.selectList(
                    new LambdaQueryWrapper<AssessSubject>()
                            .like(AssessSubject::getSubjectName, subjectName))
                    .stream().map(AssessSubject::getId).collect(Collectors.toList());
            if (subjectIds.isEmpty()) {
                qw.eq(AssessIndicatorL2::getId, -1L);
            } else {
                qw.in(AssessIndicatorL2::getSubjectId, subjectIds);
            }
        }
        return qw;
    }

    private void validate(AssessIndicatorL2 item, Long excludeId) {
        if (item.getL1Id() == null) {
            throw new BusinessException("请选择一级指标");
        }
        if (item.getSubjectId() == null) {
            item.setSubjectId(0L);
        }
        if (!StringUtils.hasText(item.getIndicatorCode())) {
            item.setIndicatorCode(generateL2Code(item.getL1Id()));
        }
        if (!StringUtils.hasText(item.getVersionNo())) {
            item.setVersionNo("1");
        }
        if (!StringUtils.hasText(item.getIndicatorName())) {
            throw new BusinessException("指标名称不能为空");
        }
        if (item.getScore() == null) {
            item.setScore(java.math.BigDecimal.ZERO);
        }
        if (item.getSortOrder() == null) {
            item.setSortOrder(0);
        }
        if (!StringUtils.hasText(item.getReportTemplate())) {
            throw new BusinessException("请选择填报模板");
        }
        if (assessIndicatorL1Mapper.selectById(item.getL1Id()) == null) {
            throw new BusinessException("一级指标不存在");
        }
        if (item.getSubjectId() != null && item.getSubjectId() > 0
                && assessSubjectMapper.selectById(item.getSubjectId()) == null) {
            throw new BusinessException("考核对象不存在");
        }
        LambdaQueryWrapper<AssessIndicatorL2> qw = new LambdaQueryWrapper<AssessIndicatorL2>()
                .eq(AssessIndicatorL2::getSubjectId, item.getSubjectId())
                .eq(AssessIndicatorL2::getIndicatorCode, item.getIndicatorCode())
                .eq(AssessIndicatorL2::getVersionNo, item.getVersionNo());
        if (excludeId != null) {
            qw.ne(AssessIndicatorL2::getId, excludeId);
        }
        if (assessIndicatorL2Mapper.selectCount(qw) > 0) {
            throw new BusinessException("该考核对象下指标代码与版本已存在");
        }
    }

    private void applyDefaults(AssessIndicatorL2 item) {
        if (item.getStatus() == null) {
            item.setStatus(1);
        }
        if (!StringUtils.hasText(item.getVersionNo())) {
            item.setVersionNo("1");
        }
        if (item.getSubjectId() == null) {
            item.setSubjectId(0L);
        }
        if (!StringUtils.hasText(item.getIndicatorCode())) {
            item.setIndicatorCode(generateL2Code(item.getL1Id()));
        }
        if (item.getScore() == null) {
            item.setScore(java.math.BigDecimal.ZERO);
        }
        if (item.getSortOrder() == null) {
            item.setSortOrder(0);
        }
    }

    private String generateL2Code(Long l1Id) {
        AssessIndicatorL1 l1 = assessIndicatorL1Mapper.selectById(l1Id);
        String prefix = l1 != null && StringUtils.hasText(l1.getIndicatorCode())
                ? l1.getIndicatorCode() : String.valueOf(l1Id);
        List<AssessIndicatorL2> siblings = assessIndicatorL2Mapper.selectList(
                new LambdaQueryWrapper<AssessIndicatorL2>()
                        .eq(AssessIndicatorL2::getL1Id, l1Id)
                        .select(AssessIndicatorL2::getIndicatorCode));
        int maxSeq = 0;
        String prefixDot = prefix + ".";
        for (AssessIndicatorL2 row : siblings) {
            String code = row.getIndicatorCode();
            if (code != null && code.startsWith(prefixDot)) {
                try {
                    maxSeq = Math.max(maxSeq, Integer.parseInt(code.substring(prefixDot.length())));
                } catch (NumberFormatException ignored) {
                    // skip non-numeric suffix
                }
            }
        }
        int next = maxSeq + 1;
        String candidate = prefix + "." + next;
        while (assessIndicatorL2Mapper.selectCount(new LambdaQueryWrapper<AssessIndicatorL2>()
                .eq(AssessIndicatorL2::getL1Id, l1Id)
                .eq(AssessIndicatorL2::getIndicatorCode, candidate)) > 0) {
            next++;
            candidate = prefix + "." + next;
        }
        return candidate;
    }

    private List<AssessIndicatorL2VO> toVoList(List<AssessIndicatorL2> records) {
        if (records == null || records.isEmpty()) {
            return new ArrayList<>();
        }
        Map<Long, String> l1Names = loadL1Names(records);
        Map<Long, String> subjectNames = loadSubjectNames(records);
        List<AssessIndicatorL2VO> list = new ArrayList<>();
        for (AssessIndicatorL2 item : records) {
            list.add(toVo(item, l1Names, subjectNames));
        }
        return list;
    }

    private AssessIndicatorL2VO toVo(AssessIndicatorL2 item) {
        Map<Long, String> l1Names = new HashMap<>();
        Map<Long, String> subjectNames = new HashMap<>();
        if (item.getL1Id() != null) {
            AssessIndicatorL1 l1 = assessIndicatorL1Mapper.selectById(item.getL1Id());
            if (l1 != null) {
                l1Names.put(l1.getId(), l1.getIndicatorName());
            }
        }
        if (item.getSubjectId() != null) {
            AssessSubject subject = assessSubjectMapper.selectById(item.getSubjectId());
            if (subject != null) {
                subjectNames.put(subject.getId(), subject.getSubjectName());
            }
        }
        return toVo(item, l1Names, subjectNames);
    }

    private AssessIndicatorL2VO toVo(AssessIndicatorL2 item, Map<Long, String> l1Names, Map<Long, String> subjectNames) {
        AssessIndicatorL2VO vo = new AssessIndicatorL2VO();
        vo.setId(item.getId());
        vo.setL1Id(item.getL1Id());
        vo.setL1IndicatorName(l1Names.getOrDefault(item.getL1Id(), ""));
        vo.setSubjectId(item.getSubjectId());
        vo.setSubjectName(subjectNames.getOrDefault(item.getSubjectId(), ""));
        vo.setIndicatorCode(item.getIndicatorCode());
        vo.setVersionNo(item.getVersionNo());
        vo.setIndicatorName(item.getIndicatorName());
        vo.setScore(item.getScore());
        vo.setSortOrder(item.getSortOrder());
        vo.setReportTemplate(item.getReportTemplate());
        vo.setReportTemplateName(templateName(item.getReportTemplate()));
        vo.setStatus(item.getStatus());
        vo.setAssessCriteria(item.getAssessCriteria());
        vo.setScoringStandard(item.getScoringStandard());
        vo.setAdvancedTargetRef(item.getAdvancedTargetRef());
        vo.setProvinceTargetRef(item.getProvinceTargetRef());
        vo.setRemark(item.getRemark());
        return vo;
    }

    private Map<Long, String> loadL1Names(List<AssessIndicatorL2> records) {
        List<Long> ids = records.stream().map(AssessIndicatorL2::getL1Id).distinct().collect(Collectors.toList());
        if (ids.isEmpty()) {
            return new HashMap<>();
        }
        return assessIndicatorL1Mapper.selectBatchIds(ids).stream()
                .collect(Collectors.toMap(AssessIndicatorL1::getId, AssessIndicatorL1::getIndicatorName, (a, b) -> a));
    }

    private Map<Long, String> loadSubjectNames(List<AssessIndicatorL2> records) {
        List<Long> ids = records.stream().map(AssessIndicatorL2::getSubjectId).distinct().collect(Collectors.toList());
        if (ids.isEmpty()) {
            return new HashMap<>();
        }
        return assessSubjectMapper.selectBatchIds(ids).stream()
                .collect(Collectors.toMap(AssessSubject::getId, AssessSubject::getSubjectName, (a, b) -> a));
    }

    private static String str(String value) {
        return value == null ? "" : value;
    }
}
