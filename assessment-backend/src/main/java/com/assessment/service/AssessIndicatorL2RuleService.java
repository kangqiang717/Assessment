package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.AssessIndicatorL2Rule;
import com.assessment.mapper.AssessIndicatorL2Mapper;
import com.assessment.mapper.AssessIndicatorL2RuleMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class AssessIndicatorL2RuleService {

    private final AssessIndicatorL2RuleMapper assessIndicatorL2RuleMapper;
    private final AssessIndicatorL2Mapper assessIndicatorL2Mapper;

    public AssessIndicatorL2RuleService(AssessIndicatorL2RuleMapper assessIndicatorL2RuleMapper,
                                        AssessIndicatorL2Mapper assessIndicatorL2Mapper) {
        this.assessIndicatorL2RuleMapper = assessIndicatorL2RuleMapper;
        this.assessIndicatorL2Mapper = assessIndicatorL2Mapper;
    }

    public List<AssessIndicatorL2Rule> listByL2Id(Long l2Id) {
        ensureL2Exists(l2Id);
        return assessIndicatorL2RuleMapper.selectList(
                new LambdaQueryWrapper<AssessIndicatorL2Rule>()
                        .eq(AssessIndicatorL2Rule::getL2Id, l2Id)
                        .orderByAsc(AssessIndicatorL2Rule::getSortOrder)
                        .orderByAsc(AssessIndicatorL2Rule::getId));
    }

    public AssessIndicatorL2Rule create(Long l2Id, AssessIndicatorL2Rule rule) {
        ensureL2Exists(l2Id);
        validate(rule);
        rule.setL2Id(l2Id);
        if (rule.getStatus() == null) {
            rule.setStatus(1);
        }
        if (rule.getSortOrder() == null) {
            rule.setSortOrder(0);
        }
        assessIndicatorL2RuleMapper.insert(rule);
        return rule;
    }

    public AssessIndicatorL2Rule update(Long l2Id, Long ruleId, AssessIndicatorL2Rule rule) {
        ensureL2Exists(l2Id);
        AssessIndicatorL2Rule existing = getRule(l2Id, ruleId);
        validate(rule);
        rule.setId(existing.getId());
        rule.setL2Id(l2Id);
        assessIndicatorL2RuleMapper.updateById(rule);
        return assessIndicatorL2RuleMapper.selectById(ruleId);
    }

    public void delete(Long l2Id, Long ruleId) {
        getRule(l2Id, ruleId);
        assessIndicatorL2RuleMapper.deleteById(ruleId);
    }

    private AssessIndicatorL2Rule getRule(Long l2Id, Long ruleId) {
        AssessIndicatorL2Rule rule = assessIndicatorL2RuleMapper.selectById(ruleId);
        if (rule == null || !l2Id.equals(rule.getL2Id())) {
            throw new BusinessException("评分规则不存在");
        }
        return rule;
    }

    private void ensureL2Exists(Long l2Id) {
        if (assessIndicatorL2Mapper.selectById(l2Id) == null) {
            throw new BusinessException("二级指标不存在");
        }
    }

    private void validate(AssessIndicatorL2Rule rule) {
        if (!StringUtils.hasText(rule.getRuleName())) {
            throw new BusinessException("规则名称不能为空");
        }
        if (rule.getScore() == null) {
            throw new BusinessException("得分不能为空");
        }
    }
}
