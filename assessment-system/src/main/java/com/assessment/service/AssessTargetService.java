package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.TargetTreeNode;
import com.assessment.entity.AssessTarget;
import com.assessment.mapper.AssessTargetMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class AssessTargetService {

    private final AssessTargetMapper assessTargetMapper;

    public AssessTargetService(AssessTargetMapper assessTargetMapper) {
        this.assessTargetMapper = assessTargetMapper;
    }

    public List<TargetTreeNode> tree(String targetName, Integer status) {
        LambdaQueryWrapper<AssessTarget> qw = new LambdaQueryWrapper<AssessTarget>()
                .orderByAsc(AssessTarget::getSortOrder)
                .orderByAsc(AssessTarget::getId);
        if (StringUtils.hasText(targetName)) {
            qw.like(AssessTarget::getTargetName, targetName);
        }
        if (status != null) {
            qw.eq(AssessTarget::getStatus, status);
        }
        List<AssessTarget> matched = assessTargetMapper.selectList(qw);
        if (!StringUtils.hasText(targetName) && status == null) {
            return buildTree(matched);
        }
        List<AssessTarget> all = assessTargetMapper.selectList(
                new LambdaQueryWrapper<AssessTarget>().orderByAsc(AssessTarget::getSortOrder));
        Map<Long, AssessTarget> allMap = new LinkedHashMap<>();
        for (AssessTarget t : all) {
            allMap.put(t.getId(), t);
        }
        Map<Long, AssessTarget> include = new LinkedHashMap<>();
        for (AssessTarget t : matched) {
            addWithAncestors(t, allMap, include);
        }
        return buildTree(new ArrayList<>(include.values()));
    }

    public List<AssessTarget> listEnabled() {
        return assessTargetMapper.selectList(new LambdaQueryWrapper<AssessTarget>()
                .eq(AssessTarget::getStatus, 1)
                .orderByAsc(AssessTarget::getSortOrder)
                .orderByAsc(AssessTarget::getId));
    }

    public AssessTarget getById(Long id) {
        AssessTarget target = assessTargetMapper.selectById(id);
        if (target == null) {
            throw new BusinessException("考核对象不存在");
        }
        return target;
    }

    public AssessTarget create(AssessTarget target) {
        validate(target, null);
        if (target.getParentId() == null) {
            target.setParentId(0L);
        }
        if (target.getStatus() == null) {
            target.setStatus(1);
        }
        if (target.getSortOrder() == null) {
            target.setSortOrder(0);
        }
        assessTargetMapper.insert(target);
        return target;
    }

    public AssessTarget update(Long id, AssessTarget target) {
        getById(id);
        validate(target, id);
        target.setId(id);
        if (target.getParentId() != null && target.getParentId().equals(id)) {
            throw new BusinessException("上级节点不能选择自己");
        }
        assessTargetMapper.updateById(target);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        long childCount = assessTargetMapper.selectCount(new LambdaQueryWrapper<AssessTarget>()
                .eq(AssessTarget::getParentId, id));
        if (childCount > 0) {
            throw new BusinessException("存在子节点，无法删除");
        }
        assessTargetMapper.deleteById(id);
    }

    private void addWithAncestors(AssessTarget node, Map<Long, AssessTarget> allMap,
                                  Map<Long, AssessTarget> include) {
        include.put(node.getId(), node);
        if (node.getParentId() != null && node.getParentId() > 0) {
            AssessTarget parent = allMap.get(node.getParentId());
            if (parent != null) {
                addWithAncestors(parent, allMap, include);
            }
        }
    }

    private List<TargetTreeNode> buildTree(List<AssessTarget> list) {
        Map<Long, TargetTreeNode> map = new LinkedHashMap<>();
        for (AssessTarget t : list) {
            map.put(t.getId(), TargetTreeNode.from(t));
        }
        List<TargetTreeNode> roots = new ArrayList<>();
        for (TargetTreeNode node : map.values()) {
            if (node.getParentId() == null || node.getParentId() == 0) {
                roots.add(node);
            } else {
                TargetTreeNode parent = map.get(node.getParentId());
                if (parent != null) {
                    parent.getChildren().add(node);
                } else {
                    roots.add(node);
                }
            }
        }
        return roots;
    }

    private void validate(AssessTarget target, Long excludeId) {
        if (!StringUtils.hasText(target.getTargetName())) {
            throw new BusinessException("对象名称不能为空");
        }
        if (!StringUtils.hasText(target.getTargetCode())) {
            throw new BusinessException("对象编码不能为空");
        }
        LambdaQueryWrapper<AssessTarget> qw = new LambdaQueryWrapper<AssessTarget>()
                .eq(AssessTarget::getTargetCode, target.getTargetCode());
        if (excludeId != null) {
            qw.ne(AssessTarget::getId, excludeId);
        }
        if (assessTargetMapper.selectCount(qw) > 0) {
            throw new BusinessException("对象编码已存在");
        }
    }
}
