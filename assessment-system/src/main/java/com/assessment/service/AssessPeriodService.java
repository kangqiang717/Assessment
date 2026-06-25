package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessPeriodMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Service
public class AssessPeriodService {

    private final AssessPeriodMapper assessPeriodMapper;

    public AssessPeriodService(AssessPeriodMapper assessPeriodMapper) {
        this.assessPeriodMapper = assessPeriodMapper;
    }

    public AssessPeriod getById(Long id) {
        AssessPeriod period = assessPeriodMapper.selectById(id);
        if (period == null) {
            throw new BusinessException("考核周期不存在");
        }
        return period;
    }

    public AssessPeriod create(AssessPeriod period) {
        fillDefaults(period);
        validate(period);
        if (!StringUtils.hasText(period.getPeriodCode())) {
            period.setPeriodCode(generatePeriodCode());
        }
        checkCodeUnique(period.getPeriodCode(), null);
        period.setAuditStartDate(null);
        assessPeriodMapper.insert(period);
        return period;
    }

    public AssessPeriod update(Long id, AssessPeriod period) {
        AssessPeriod existing = getById(id);
        if (period.getIsTemplate() == null) {
            period.setIsTemplate(existing.getIsTemplate());
        }
        if (!StringUtils.hasText(period.getPeriodCode())) {
            period.setPeriodCode(existing.getPeriodCode());
        }
        fillDefaults(period);
        validate(period);
        checkCodeUnique(period.getPeriodCode(), id);
        period.setId(id);
        assessPeriodMapper.updateById(period);
        return assessPeriodMapper.selectById(id);
    }

    public void delete(Long id) {
        getById(id);
        assessPeriodMapper.deleteById(id);
    }

    private String generatePeriodCode() {
        return "PC" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));
    }

    private boolean isPeriodTemplate(AssessPeriod period) {
        if (period.getIsTemplate() != null && period.getIsTemplate() == 1) {
            return true;
        }
        return StringUtils.hasText(period.getCronExpression());
    }

    private void validate(AssessPeriod period) {
        if (!StringUtils.hasText(period.getPeriodName())) {
            throw new BusinessException("周期名称不能为空");
        }
        if (!StringUtils.hasText(period.getPeriodType())) {
            throw new BusinessException("周期类型不能为空");
        }
        if (isPeriodTemplate(period)) {
            if (!"ONE_TIME".equals(period.getPeriodType())
                    && !StringUtils.hasText(period.getCronExpression())) {
                throw new BusinessException("Cron 表达式不能为空");
            }
        } else if (period.getStartDate() == null || period.getEndDate() == null) {
            throw new BusinessException("起止日期不能为空");
        } else if (period.getStartDate().isAfter(period.getEndDate())) {
            throw new BusinessException("开始日期不能晚于结束日期");
        }
    }

    private void fillDefaults(AssessPeriod period) {
        if (period.getIsTemplate() == null) {
            period.setIsTemplate(StringUtils.hasText(period.getCronExpression()) ? 1 : 0);
        }
        period.setAuditStartDate(null);
        if (!StringUtils.hasText(period.getStatus())) {
            period.setStatus(period.getIsTemplate() != null && period.getIsTemplate() == 1 ? "ACTIVE" : "DRAFT");
        }
        if (isPeriodTemplate(period)) {
            period.setIsTemplate(1);
            LocalDate today = LocalDate.now();
            if (period.getStartDate() == null) {
                period.setStartDate(today);
            }
            if (period.getEndDate() == null) {
                period.setEndDate(today.plusYears(10));
            }
        }
    }

    private void checkCodeUnique(String code, Long excludeId) {
        LambdaQueryWrapper<AssessPeriod> qw = new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getPeriodCode, code);
        if (excludeId != null) {
            qw.ne(AssessPeriod::getId, excludeId);
        }
        if (assessPeriodMapper.selectCount(qw) > 0) {
            throw new BusinessException("周期编码已存在: " + code);
        }
    }
}
