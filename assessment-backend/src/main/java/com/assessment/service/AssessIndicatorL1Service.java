package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.AssessIndicatorL1;
import com.assessment.mapper.AssessIndicatorL1Mapper;
import com.assessment.util.ExcelUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;

@Service
public class AssessIndicatorL1Service {

    private static final String[] EXPORT_HEADERS = {
            "一级指标代码", "一级指标名称", "指标术语", "排序", "状态", "备注"
    };

    private final AssessIndicatorL1Mapper assessIndicatorL1Mapper;
    private final JdbcTemplate jdbcTemplate;

    public AssessIndicatorL1Service(AssessIndicatorL1Mapper assessIndicatorL1Mapper,
                                    JdbcTemplate jdbcTemplate) {
        this.assessIndicatorL1Mapper = assessIndicatorL1Mapper;
        this.jdbcTemplate = jdbcTemplate;
    }

    public Page<AssessIndicatorL1> page(long page, long size, String indicatorName) {
        return assessIndicatorL1Mapper.selectPage(new Page<>(page, size), buildQuery(indicatorName));
    }

    public List<AssessIndicatorL1> listAll(String indicatorName) {
        return assessIndicatorL1Mapper.selectList(buildQuery(indicatorName));
    }

    public AssessIndicatorL1 getById(Long id) {
        AssessIndicatorL1 item = assessIndicatorL1Mapper.selectById(id);
        if (item == null) {
            throw new BusinessException("一级指标不存在");
        }
        return item;
    }

    public AssessIndicatorL1 create(AssessIndicatorL1 item) {
        validate(item, null);
        if (!StringUtils.hasText(item.getIndicatorCode())) {
            item.setIndicatorCode(generateL1Code());
        }
        if (item.getStatus() == null) {
            item.setStatus(1);
        }
        if (item.getSortOrder() == null) {
            item.setSortOrder(0);
        }
        assessIndicatorL1Mapper.insert(item);
        return item;
    }

    public AssessIndicatorL1 update(Long id, AssessIndicatorL1 item) {
        getById(id);
        validate(item, id);
        item.setId(id);
        assessIndicatorL1Mapper.updateById(item);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        assessIndicatorL1Mapper.deleteById(id);
    }

    public void exportExcel(HttpServletResponse response, String indicatorName) throws Exception {
        List<AssessIndicatorL1> list = listAll(indicatorName);
        List<String[]> rows = new ArrayList<>();
        for (AssessIndicatorL1 item : list) {
            rows.add(new String[]{
                    str(item.getIndicatorCode()),
                    str(item.getIndicatorName()),
                    str(item.getTerminology()),
                    String.valueOf(item.getSortOrder() == null ? 0 : item.getSortOrder()),
                    item.getStatus() != null && item.getStatus() == 1 ? "启用" : "停用",
                    str(item.getRemark())
            });
        }
        ExcelUtil.writeXlsx(response, "一级指标.xlsx", EXPORT_HEADERS, rows);
    }

    private LambdaQueryWrapper<AssessIndicatorL1> buildQuery(String indicatorName) {
        LambdaQueryWrapper<AssessIndicatorL1> qw = new LambdaQueryWrapper<AssessIndicatorL1>()
                .orderByAsc(AssessIndicatorL1::getSortOrder)
                .orderByAsc(AssessIndicatorL1::getId);
        if (StringUtils.hasText(indicatorName)) {
            qw.and(w -> w.like(AssessIndicatorL1::getIndicatorName, indicatorName)
                    .or().like(AssessIndicatorL1::getIndicatorCode, indicatorName));
        }
        return qw;
    }

    private void validate(AssessIndicatorL1 item, Long excludeId) {
        if (!StringUtils.hasText(item.getIndicatorCode())) {
            if (excludeId == null) {
                item.setIndicatorCode(generateL1Code());
            } else {
                throw new BusinessException("一级指标代码不能为空");
            }
        }
        if (!StringUtils.hasText(item.getIndicatorName())) {
            throw new BusinessException("一级指标名称不能为空");
        }
        if (item.getSortOrder() == null) {
            throw new BusinessException("排序不能为空");
        }
        if (countByCodeConflict(item.getIndicatorCode(), excludeId) > 0) {
            throw new BusinessException("一级指标代码已存在");
        }
    }

    private int countByCodeConflict(String code, Long excludeId) {
        if (excludeId == null) {
            Integer count = jdbcTemplate.queryForObject(
                    "SELECT COUNT(1) FROM assess_indicator_l1 WHERE indicator_code = ?",
                    Integer.class, code);
            return count == null ? 0 : count;
        }
        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(1) FROM assess_indicator_l1 WHERE indicator_code = ? AND id <> ?",
                Integer.class, code, excludeId);
        return count == null ? 0 : count;
    }

    private static String str(String value) {
        return value == null ? "" : value;
    }

    private String generateL1Code() {
        Long maxNum = jdbcTemplate.queryForObject(
                "SELECT IFNULL(MAX(CAST(indicator_code AS UNSIGNED)), 0) FROM assess_indicator_l1 " +
                        "WHERE indicator_code REGEXP '^[0-9]+$'",
                Long.class);
        long next = (maxNum == null ? 0L : maxNum) + 1;
        String candidate = String.valueOf(next);
        while (countByCodeConflict(candidate, null) > 0) {
            next++;
            candidate = String.valueOf(next);
        }
        return candidate;
    }
}
