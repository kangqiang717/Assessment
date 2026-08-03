package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.AssignIdsRequest;
import com.assessment.entity.SysRole;
import com.assessment.entity.SysUserRole;
import com.assessment.mapper.SysRoleMapper;
import com.assessment.mapper.SysRolePermissionMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.assessment.entity.SysRolePermission;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class SysRoleService {

    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;
    private final SysRolePermissionMapper sysRolePermissionMapper;

    public SysRoleService(SysRoleMapper sysRoleMapper, SysUserRoleMapper sysUserRoleMapper,
                          SysRolePermissionMapper sysRolePermissionMapper) {
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
        this.sysRolePermissionMapper = sysRolePermissionMapper;
    }

    public List<SysRole> listAll() {
        return sysRoleMapper.selectList(new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getStatus, 1)
                .orderByAsc(SysRole::getSortOrder));
    }

    public Page<SysRole> page(long page, long size, String keyword) {
        LambdaQueryWrapper<SysRole> qw = new LambdaQueryWrapper<SysRole>()
                .orderByAsc(SysRole::getSortOrder);
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(SysRole::getRoleName, keyword)
                    .or().like(SysRole::getRoleCode, keyword));
        }
        return sysRoleMapper.selectPage(new Page<>(page, size), qw);
    }

    public SysRole getById(Long id) {
        SysRole role = sysRoleMapper.selectById(id);
        if (role == null) {
            throw new BusinessException("角色不存在");
        }
        return role;
    }

    public SysRole create(SysRole role) {
        validateRole(role, null);
        if (role.getStatus() == null) {
            role.setStatus(1);
        }
        if (role.getSortOrder() == null) {
            role.setSortOrder(0);
        }
        sysRoleMapper.insert(role);
        return role;
    }

    public SysRole update(Long id, SysRole role) {
        getById(id);
        validateRole(role, id);
        role.setId(id);
        sysRoleMapper.updateById(role);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        Long count = sysUserRoleMapper.selectCount(new LambdaQueryWrapper<SysUserRole>()
                .eq(SysUserRole::getRoleId, id));
        if (count != null && count > 0) {
            throw new BusinessException("角色已分配用户，无法删除");
        }
        sysRoleMapper.deleteById(id);
    }

    public List<Long> userIds(Long roleId) {
        getById(roleId);
        return sysUserRoleMapper.selectUserIdsByRoleId(roleId);
    }

    public List<Long> permissionIds(Long roleId) {
        getById(roleId);
        return sysRolePermissionMapper.selectPermissionIdsByRoleId(roleId);
    }

    @Transactional
    public void assignPermissions(Long roleId, AssignIdsRequest request) {
        getById(roleId);
        sysRolePermissionMapper.deleteByRoleId(roleId);
        if (request.getIds() == null) {
            return;
        }
        for (Long permId : request.getIds()) {
            SysRolePermission rp = new SysRolePermission();
            rp.setRoleId(roleId);
            rp.setPermissionId(permId);
            sysRolePermissionMapper.insert(rp);
        }
    }

    @Transactional
    public void assignUsers(Long roleId, AssignIdsRequest request) {
        getById(roleId);
        sysUserRoleMapper.deleteByRoleId(roleId);
        if (request.getIds() == null) {
            return;
        }
        for (Long userId : request.getIds()) {
            SysUserRole ur = new SysUserRole();
            ur.setUserId(userId);
            ur.setRoleId(roleId);
            sysUserRoleMapper.insert(ur);
        }
    }

    private void validateRole(SysRole role, Long excludeId) {
        if (!StringUtils.hasText(role.getRoleCode())) {
            throw new BusinessException("角色编码不能为空");
        }
        if (!StringUtils.hasText(role.getRoleName())) {
            throw new BusinessException("角色名称不能为空");
        }
        LambdaQueryWrapper<SysRole> qw = new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getRoleCode, role.getRoleCode());
        if (excludeId != null) {
            qw.ne(SysRole::getId, excludeId);
        }
        if (sysRoleMapper.selectCount(qw) > 0) {
            throw new BusinessException("角色编码已存在");
        }
    }
}
