package com.assessment.service;

import com.assessment.dto.IndicatorTreeNode;
import com.assessment.entity.AssessIndicatorL1;
import com.assessment.entity.AssessIndicatorL2;
import com.assessment.mapper.AssessIndicatorL1Mapper;
import com.assessment.mapper.AssessIndicatorL2Mapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.assessment.util.IndicatorCodeUtil;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class IndicatorTreeService {

    private final AssessIndicatorL1Mapper assessIndicatorL1Mapper;
    private final AssessIndicatorL2Mapper assessIndicatorL2Mapper;

    public IndicatorTreeService(AssessIndicatorL1Mapper assessIndicatorL1Mapper,
                                AssessIndicatorL2Mapper assessIndicatorL2Mapper) {
        this.assessIndicatorL1Mapper = assessIndicatorL1Mapper;
        this.assessIndicatorL2Mapper = assessIndicatorL2Mapper;
    }

    public List<IndicatorTreeNode> tree() {
        List<AssessIndicatorL1> l1List = assessIndicatorL1Mapper.selectList(
                new LambdaQueryWrapper<AssessIndicatorL1>()
                        .eq(AssessIndicatorL1::getStatus, 1)
                        .orderByAsc(AssessIndicatorL1::getSortOrder));
        l1List.sort((a, b) -> IndicatorCodeUtil.compare(a.getIndicatorCode(), b.getIndicatorCode()));
        List<AssessIndicatorL2> l2List = assessIndicatorL2Mapper.selectList(
                new LambdaQueryWrapper<AssessIndicatorL2>()
                        .eq(AssessIndicatorL2::getStatus, 1)
                        .orderByAsc(AssessIndicatorL2::getSortOrder));
        l2List.sort((a, b) -> IndicatorCodeUtil.compare(a.getIndicatorCode(), b.getIndicatorCode()));
        Map<Long, List<AssessIndicatorL2>> l2ByL1 = l2List.stream()
                .collect(Collectors.groupingBy(AssessIndicatorL2::getL1Id));
        List<IndicatorTreeNode> roots = new ArrayList<>();
        for (AssessIndicatorL1 l1 : l1List) {
            IndicatorTreeNode node = new IndicatorTreeNode();
            node.setId(l1.getId());
            node.setParentId(0L);
            node.setNodeType("L1");
            node.setCode(l1.getIndicatorCode());
            node.setName(l1.getIndicatorName());
            List<AssessIndicatorL2> children = l2ByL1.getOrDefault(l1.getId(), new ArrayList<>());
            for (AssessIndicatorL2 l2 : children) {
                IndicatorTreeNode child = new IndicatorTreeNode();
                child.setId(l2.getId());
                child.setParentId(l1.getId());
                child.setNodeType("L2");
                child.setCode(l2.getIndicatorCode());
                child.setName(l2.getIndicatorName());
                child.setScore(l2.getScore());
                child.setReportTemplate(l2.getReportTemplate());
                child.setAssessCriteria(l2.getAssessCriteria());
                child.setScoringStandard(l2.getScoringStandard());
                node.getChildren().add(child);
            }
            roots.add(node);
        }
        return roots;
    }
}
