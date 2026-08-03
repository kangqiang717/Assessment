package com.assessment.dto;

import com.assessment.entity.AssessTarget;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Data
public class TargetTreeNode {

    private Long id;
    private Long parentId;
    private String targetCode;
    private String targetName;
    private Integer sortOrder;
    private Integer status;
    private String remark;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createdAt;

    private List<TargetTreeNode> children = new ArrayList<>();

    public static TargetTreeNode from(AssessTarget target) {
        TargetTreeNode node = new TargetTreeNode();
        node.setId(target.getId());
        node.setParentId(target.getParentId());
        node.setTargetCode(target.getTargetCode());
        node.setTargetName(target.getTargetName());
        node.setSortOrder(target.getSortOrder());
        node.setStatus(target.getStatus());
        node.setRemark(target.getRemark());
        node.setCreatedAt(target.getCreatedAt());
        return node;
    }
}
