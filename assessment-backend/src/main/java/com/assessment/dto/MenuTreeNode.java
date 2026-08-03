package com.assessment.dto;

import com.assessment.entity.SysPermission;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class MenuTreeNode {

    private Long id;
    private Long parentId;
    private String permCode;
    private String permName;
    private String permType;
    private String path;
    private String icon;
    private Integer sortOrder;
    private Integer status;
    private List<MenuTreeNode> children = new ArrayList<>();

    public static MenuTreeNode from(SysPermission p) {
        MenuTreeNode node = new MenuTreeNode();
        node.setId(p.getId());
        node.setParentId(p.getParentId());
        node.setPermCode(p.getPermCode());
        node.setPermName(p.getPermName());
        node.setPermType(p.getPermType());
        node.setPath(p.getPath());
        node.setIcon(p.getIcon());
        node.setSortOrder(p.getSortOrder());
        node.setStatus(p.getStatus());
        return node;
    }
}
