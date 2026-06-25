package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.datasource.SqlQueryExecutor;
import com.assessment.dto.SqlPreviewRequest;
import com.assessment.dto.SqlPreviewResult;
import com.assessment.entity.AssessIndicator;
import com.assessment.entity.SysDatasource;
import com.assessment.mapper.AssessIndicatorMapper;
import com.assessment.mapper.SysDatasourceMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;

@Service
public class AssessIndicatorService {

    private final AssessIndicatorMapper assessIndicatorMapper;
    private final SysDatasourceMapper sysDatasourceMapper;

    public AssessIndicatorService(AssessIndicatorMapper assessIndicatorMapper,
                                  SysDatasourceMapper sysDatasourceMapper) {
        this.assessIndicatorMapper = assessIndicatorMapper;
        this.sysDatasourceMapper = sysDatasourceMapper;
    }

    public Page<AssessIndicator> page(long page, long size, String indicatorType) {
        LambdaQueryWrapper<AssessIndicator> qw = new LambdaQueryWrapper<AssessIndicator>()
                .orderByDesc(AssessIndicator::getIsRequired)
                .orderByAsc(AssessIndicator::getId);
        if (StringUtils.hasText(indicatorType)) {
            qw.eq(AssessIndicator::getIndicatorType, indicatorType);
        }
        return assessIndicatorMapper.selectPage(new Page<>(page, size), qw);
    }

    public AssessIndicator getById(Long id) {
        AssessIndicator item = assessIndicatorMapper.selectById(id);
        if (item == null) {
            throw new BusinessException("考核指标不存在");
        }
        return item;
    }

    public AssessIndicator create(AssessIndicator indicator) {
        validate(indicator, null);
        applyDefaults(indicator);
        assessIndicatorMapper.insert(indicator);
        return indicator;
    }

    public AssessIndicator update(Long id, AssessIndicator indicator) {
        if (assessIndicatorMapper.selectById(id) == null) {
            throw new BusinessException("考核指标不存在");
        }
        validate(indicator, id);
        indicator.setId(id);
        applyDefaults(indicator);
        assessIndicatorMapper.updateById(indicator);
        return assessIndicatorMapper.selectById(id);
    }

    public void delete(Long id) {
        if (assessIndicatorMapper.selectById(id) == null) {
            throw new BusinessException("考核指标不存在");
        }
        assessIndicatorMapper.deleteById(id);
    }

    public SqlPreviewResult previewSql(SqlPreviewRequest req) {
        if (req.getDatasourceId() == null) {
            throw new BusinessException("请选择数据源");
        }
        SysDatasource ds = sysDatasourceMapper.selectById(req.getDatasourceId());
        if (ds == null) {
            throw new BusinessException("数据源不存在");
        }
        if (ds.getStatus() != null && ds.getStatus() == 0) {
            throw new BusinessException("数据源已停用");
        }
        return SqlQueryExecutor.preview(ds, req.getDbCatalog(), req.getDbSchema(),
                req.getSql(), req.getMaxRows());
    }

    private void validate(AssessIndicator item, Long excludeId) {
        if (!StringUtils.hasText(item.getIndicatorCode())) {
            throw new BusinessException("请输入指标编码");
        }
        if (!StringUtils.hasText(item.getIndicatorName())) {
            throw new BusinessException("请输入指标名称");
        }
        if (!StringUtils.hasText(item.getIndicatorType())) {
            throw new BusinessException("请选择指标类型");
        }
        if ("A".equalsIgnoreCase(item.getIndicatorType())) {
            if (item.getDatasourceId() == null) {
                throw new BusinessException("A类指标请选择数据源");
            }
            if (!StringUtils.hasText(item.getDbCatalog())) {
                throw new BusinessException("A类指标请选择数据库");
            }
            if (!StringUtils.hasText(item.getQuerySql())) {
                throw new BusinessException("A类指标请填写取数 SQL");
            }
            SqlQueryExecutor.validateSelectOnly(item.getQuerySql());
            SysDatasource ds = sysDatasourceMapper.selectById(item.getDatasourceId());
            if (ds == null) {
                throw new BusinessException("数据源不存在");
            }
        } else {
            item.setDatasourceId(null);
            item.setDbCatalog(null);
            item.setDbSchema(null);
            item.setQuerySql(null);
        }
        LambdaQueryWrapper<AssessIndicator> qw = new LambdaQueryWrapper<AssessIndicator>()
                .eq(AssessIndicator::getIndicatorCode, item.getIndicatorCode());
        if (excludeId != null) {
            qw.ne(AssessIndicator::getId, excludeId);
        }
        if (assessIndicatorMapper.selectCount(qw) > 0) {
            throw new BusinessException("指标编码已存在");
        }
    }

    private void applyDefaults(AssessIndicator item) {
        if (item.getWeight() == null) {
            item.setWeight(BigDecimal.ZERO);
        }
        if (item.getIsRequired() == null) {
            item.setIsRequired(0);
        }
        if (item.getVersionNo() == null) {
            item.setVersionNo(1);
        }
        if (item.getStatus() == null) {
            item.setStatus(1);
        }
    }
}
