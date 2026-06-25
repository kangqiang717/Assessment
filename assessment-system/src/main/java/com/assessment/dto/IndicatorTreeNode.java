package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Data
public class IndicatorTreeNode {

    private Long id;
    private Long parentId;
    private String nodeType;
    private String code;
    private String name;
    private BigDecimal score;
    private String reportTemplate;
    private String assessCriteria;
    private String scoringStandard;
    private List<IndicatorTreeNode> children = new ArrayList<>();
}
