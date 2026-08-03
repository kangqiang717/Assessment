package com.assessment.dto;

import com.assessment.entity.SysOrg;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class OrgTreeNode {

    private Long id;
    private Long parentId;
    private String orgName;
    private String orgCode;
    private String orgType;
    private Integer sortOrder;
    private List<OrgTreeNode> children = new ArrayList<>();

    public static OrgTreeNode from(SysOrg org) {
        OrgTreeNode node = new OrgTreeNode();
        node.setId(org.getId());
        node.setParentId(org.getParentId());
        node.setOrgName(org.getOrgName());
        node.setOrgCode(org.getOrgCode());
        node.setOrgType(org.getOrgType());
        node.setSortOrder(org.getSortOrder());
        return node;
    }
}
