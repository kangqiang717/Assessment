package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.MenuTreeNode;
import com.assessment.entity.SysPermission;
import com.assessment.mapper.SysPermissionMapper;
import com.assessment.mapper.SysRolePermissionMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.assessment.entity.SysRolePermission;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class SysPermissionService {

    private final SysPermissionMapper sysPermissionMapper;
    private final SysRolePermissionMapper sysRolePermissionMapper;
    private final SysUserRoleMapper sysUserRoleMapper;

    public SysPermissionService(SysPermissionMapper sysPermissionMapper,
                                SysRolePermissionMapper sysRolePermissionMapper,
                                SysUserRoleMapper sysUserRoleMapper) {
        this.sysPermissionMapper = sysPermissionMapper;
        this.sysRolePermissionMapper = sysRolePermissionMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
    }

    public List<MenuTreeNode> tree(String permName, Integer status) {
        LambdaQueryWrapper<SysPermission> qw = new LambdaQueryWrapper<SysPermission>()
                .orderByAsc(SysPermission::getSortOrder)
                .orderByAsc(SysPermission::getId);
        if (StringUtils.hasText(permName)) {
            qw.like(SysPermission::getPermName, permName);
        }
        if (status != null) {
            qw.eq(SysPermission::getStatus, status);
        }
        List<SysPermission> matched = sysPermissionMapper.selectList(qw);
        if (!StringUtils.hasText(permName) && status == null) {
            return buildTree(matched);
        }
        List<SysPermission> all = sysPermissionMapper.selectList(
                new LambdaQueryWrapper<SysPermission>().orderByAsc(SysPermission::getSortOrder));
        Map<Long, SysPermission> allMap = new LinkedHashMap<>();
        for (SysPermission p : all) {
            allMap.put(p.getId(), p);
        }
        Map<Long, SysPermission> include = new LinkedHashMap<>();
        for (SysPermission p : matched) {
            addWithAncestors(p, allMap, include);
        }
        return buildTree(new ArrayList<>(include.values()));
    }

    /** 当前登录用户可见导航（status=1 且已授权） */
    public List<MenuTreeNode> navForUser(Long userId, List<String> roleCodes) {
        Set<Long> permIds = new HashSet<>();
        if (roleCodes != null) {
            for (String code : roleCodes) {
                if ("SYSTEM_ADMIN".equals(code) || "PLATFORM_ADMIN".equals(code)) {
                    permIds.addAll(sysPermissionMapper.selectList(null).stream()
                            .map(SysPermission::getId).collect(Collectors.toSet()));
                    break;
                }
            }
        }
        if (permIds.isEmpty() && userId != null) {
            for (Long roleId : sysUserRoleMapper.selectRoleIdsByUserId(userId)) {
                permIds.addAll(sysRolePermissionMapper.selectPermissionIdsByRoleId(roleId));
            }
        }
        if (permIds.isEmpty()) {
            return new ArrayList<>();
        }
        List<SysPermission> visible = sysPermissionMapper.selectList(
                new LambdaQueryWrapper<SysPermission>()
                        .in(SysPermission::getId, permIds)
                        .eq(SysPermission::getStatus, 1)
                        .orderByAsc(SysPermission::getSortOrder)
                        .orderByAsc(SysPermission::getId));
        return pruneNavTree(buildTree(visible));
    }

    private List<MenuTreeNode> pruneNavTree(List<MenuTreeNode> nodes) {
        List<MenuTreeNode> result = new ArrayList<>();
        for (MenuTreeNode node : nodes) {
            if (node.getChildren() != null && !node.getChildren().isEmpty()) {
                node.setChildren(pruneNavTree(node.getChildren()));
            }
            boolean isDir = "DIR".equals(node.getPermType());
            boolean hasChildren = node.getChildren() != null && !node.getChildren().isEmpty();
            if (isDir && !hasChildren) {
                continue;
            }
            if (!isDir && (node.getPath() == null || "#".equals(node.getPath()))) {
                continue;
            }
            result.add(node);
        }
        return result;
    }

    public SysPermission getById(Long id) {
        SysPermission perm = sysPermissionMapper.selectById(id);
        if (perm == null) {
            throw new BusinessException("菜单不存在");
        }
        return perm;
    }

    public SysPermission create(SysPermission perm) {
        validate(perm, null);
        normalize(perm);
        if (perm.getParentId() == null) {
            perm.setParentId(0L);
        }
        if (perm.getStatus() == null) {
            perm.setStatus(1);
        }
        if (perm.getSortOrder() == null) {
            perm.setSortOrder(0);
        }
        sysPermissionMapper.insert(perm);
        return perm;
    }

    public SysPermission update(Long id, SysPermission perm) {
        SysPermission existing = getById(id);
        validate(perm, id);
        normalize(perm);
        if (perm.getParentId() == null) {
            perm.setParentId(existing.getParentId());
        }
        if (perm.getParentId() != null && perm.getParentId().equals(id)) {
            throw new BusinessException("上级菜单不能选择自己");
        }
        Integer status = perm.getStatus() != null ? perm.getStatus() : existing.getStatus();
        LambdaUpdateWrapper<SysPermission> uw = new LambdaUpdateWrapper<SysPermission>()
                .eq(SysPermission::getId, id)
                .set(SysPermission::getParentId, perm.getParentId())
                .set(SysPermission::getPermName, perm.getPermName())
                .set(SysPermission::getPermCode, perm.getPermCode())
                .set(SysPermission::getPermType, perm.getPermType())
                .set(SysPermission::getPath, perm.getPath())
                .set(SysPermission::getIcon, perm.getIcon())
                .set(SysPermission::getSortOrder, perm.getSortOrder() != null ? perm.getSortOrder() : existing.getSortOrder())
                .set(SysPermission::getStatus, status);
        sysPermissionMapper.update(null, uw);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        if (sysPermissionMapper.countByParentId(id) > 0) {
            throw new BusinessException("存在子菜单，无法删除");
        }
        if (sysPermissionMapper.countRoleRef(id) > 0) {
            throw new BusinessException("菜单已授权给角色，无法删除");
        }
        sysPermissionMapper.deleteById(id);
    }

    /**
     * 将 sys_permission 与前端 MainLayout / router 定义对齐（可重复执行）。
     */
    @Transactional
    public int syncFromLayout() {
        List<MenuDef> defs = buildLayoutMenus();
        Set<String> keepCodes = new HashSet<>();
        for (MenuDef def : defs) {
            keepCodes.add(def.permCode);
        }

        List<SysPermission> existing = sysPermissionMapper.selectList(null);
        for (SysPermission p : existing) {
            if (!keepCodes.contains(p.getPermCode())) {
                sysRolePermissionMapper.delete(new LambdaQueryWrapper<SysRolePermission>()
                        .eq(SysRolePermission::getPermissionId, p.getId()));
                sysPermissionMapper.deleteById(p.getId());
            }
        }

        Map<String, Long> codeToId = new LinkedHashMap<>();
        int changed = 0;
        for (MenuDef def : defs) {
            SysPermission perm = sysPermissionMapper.selectOne(new LambdaQueryWrapper<SysPermission>()
                    .eq(SysPermission::getPermCode, def.permCode)
                    .last("LIMIT 1"));
            Long parentId = 0L;
            if (StringUtils.hasText(def.parentCode)) {
                parentId = codeToId.getOrDefault(def.parentCode, 0L);
            }
            if (perm == null) {
                perm = new SysPermission();
                perm.setParentId(parentId);
                perm.setPermCode(def.permCode);
                perm.setPermName(def.permName);
                perm.setPermType(def.permType);
                perm.setPath(def.path);
                perm.setSortOrder(def.sortOrder);
                perm.setStatus(1);
                sysPermissionMapper.insert(perm);
                changed++;
            } else {
                perm.setParentId(parentId);
                perm.setPermName(def.permName);
                perm.setPermType(def.permType);
                perm.setPath(def.path);
                perm.setSortOrder(def.sortOrder);
                // 保留管理员设置的可见/隐藏状态，不同步覆盖 status
                sysPermissionMapper.updateById(perm);
                changed++;
            }
            codeToId.put(def.permCode, perm.getId());
        }

        bindRoleMenus(1L, codeToId.keySet());
        bindRoleMenus(3L, new HashSet<>(Arrays.asList(
                "dashboard", "notices", "fill", "fill:pending", "fill:done")));
        return changed;
    }

    private void bindRoleMenus(Long roleId, Set<String> permCodes) {
        sysRolePermissionMapper.deleteByRoleId(roleId);
        for (String code : permCodes) {
            SysPermission perm = sysPermissionMapper.selectOne(new LambdaQueryWrapper<SysPermission>()
                    .eq(SysPermission::getPermCode, code)
                    .last("LIMIT 1"));
            if (perm != null) {
                SysRolePermission rp = new SysRolePermission();
                rp.setRoleId(roleId);
                rp.setPermissionId(perm.getId());
                sysRolePermissionMapper.insert(rp);
            }
        }
    }

    private List<MenuDef> buildLayoutMenus() {
        List<MenuDef> list = new ArrayList<>();
        list.add(new MenuDef(null, "dashboard", "首页", "MENU", "/dashboard", 1));
        list.add(new MenuDef(null, "notices", "通知公告", "MENU", "/notices", 2));
        list.add(new MenuDef(null, "assess-mgmt", "考核管理", "DIR", "#", 3));
        list.add(new MenuDef("assess-mgmt", "assess:period", "考核周期", "MENU", "/periods", 1));
        list.add(new MenuDef("assess-mgmt", "assess:indicator", "考核指标", "MENU", "/indicators", 2));
        list.add(new MenuDef("assess-mgmt", "assess:task", "考核任务", "MENU", "/tasks", 3));
        list.add(new MenuDef(null, "fill", "考核信息填报", "DIR", "#", 4));
        list.add(new MenuDef("fill", "fill:pending", "待填报", "MENU", "/fill/pending", 1));
        list.add(new MenuDef("fill", "fill:done", "已填报", "MENU", "/fill/done", 2));
        list.add(new MenuDef(null, "audit", "考核信息审核", "DIR", "#", 5));
        list.add(new MenuDef("audit", "audit:pending", "待审核", "MENU", "/audit/pending", 1));
        list.add(new MenuDef("audit", "audit:done", "已审核", "MENU", "/audit/done", 2));
        list.add(new MenuDef(null, "assess:result", "考核结果", "MENU", "/assessment-results", 6));
        list.add(new MenuDef(null, "system", "系统管理", "DIR", "#", 7));
        list.add(new MenuDef("system", "system:org", "组织机构", "MENU", "/system/org", 1));
        list.add(new MenuDef("system", "system:user", "用户管理", "MENU", "/system/users", 2));
        list.add(new MenuDef("system", "system:role", "角色管理", "MENU", "/system/roles", 3));
        list.add(new MenuDef("system", "system:menu", "菜单管理", "MENU", "/system/menus", 4));
        list.add(new MenuDef("system", "system:dict", "字典管理", "MENU", "/system/dicts", 5));
        list.add(new MenuDef("system", "system:scheduled-task", "任务管理", "MENU", "/system/scheduled-tasks", 6));
        list.add(new MenuDef("system", "system:datasource", "数据源", "MENU", "/system/datasources", 7));
        list.add(new MenuDef("system", "system:notice", "通知公告管理", "MENU", "/system/notices", 8));
        return list;
    }

    private static final class MenuDef {
        private final String parentCode;
        private final String permCode;
        private final String permName;
        private final String permType;
        private final String path;
        private final int sortOrder;

        private MenuDef(String parentCode, String permCode, String permName, String permType, String path, int sortOrder) {
            this.parentCode = parentCode;
            this.permCode = permCode;
            this.permName = permName;
            this.permType = permType;
            this.path = path;
            this.sortOrder = sortOrder;
        }
    }

    private void addWithAncestors(SysPermission node, Map<Long, SysPermission> allMap,
                                  Map<Long, SysPermission> include) {
        include.put(node.getId(), node);
        if (node.getParentId() != null && node.getParentId() > 0) {
            SysPermission parent = allMap.get(node.getParentId());
            if (parent != null) {
                addWithAncestors(parent, allMap, include);
            }
        }
    }

    private List<MenuTreeNode> buildTree(List<SysPermission> list) {
        Map<Long, MenuTreeNode> map = new LinkedHashMap<>();
        for (SysPermission p : list) {
            map.put(p.getId(), MenuTreeNode.from(p));
        }
        List<MenuTreeNode> roots = new ArrayList<>();
        for (MenuTreeNode node : map.values()) {
            if (node.getParentId() == null || node.getParentId() == 0) {
                roots.add(node);
            } else {
                MenuTreeNode parent = map.get(node.getParentId());
                if (parent != null) {
                    parent.getChildren().add(node);
                } else {
                    roots.add(node);
                }
            }
        }
        return roots;
    }

    private void validate(SysPermission perm, Long excludeId) {
        if (!StringUtils.hasText(perm.getPermName())) {
            throw new BusinessException("菜单名称不能为空");
        }
        if (!StringUtils.hasText(perm.getPermCode())) {
            throw new BusinessException("权限标识不能为空");
        }
        if (!StringUtils.hasText(perm.getPermType())) {
            throw new BusinessException("菜单类型不能为空");
        }
        LambdaQueryWrapper<SysPermission> qw = new LambdaQueryWrapper<SysPermission>()
                .eq(SysPermission::getPermCode, perm.getPermCode());
        if (excludeId != null) {
            qw.ne(SysPermission::getId, excludeId);
        }
        if (sysPermissionMapper.selectCount(qw) > 0) {
            throw new BusinessException("权限标识已存在");
        }
    }

    private void normalize(SysPermission perm) {
        if ("DIR".equals(perm.getPermType()) && !StringUtils.hasText(perm.getPath())) {
            perm.setPath("#");
        }
    }
}
