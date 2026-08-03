package com.assessment.portalsso;

import com.assessment.common.BusinessException;
import com.assessment.entity.SysRole;
import com.assessment.entity.SysUser;
import com.assessment.entity.SysUserRole;
import com.assessment.mapper.SysRoleMapper;
import com.assessment.mapper.SysUserMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.assessment.security.LoginUser;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

@Service
public class PortalSsoUserSyncService {

    private final PortalSsoProperties properties;
    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;
    private final PasswordEncoder passwordEncoder;

    public PortalSsoUserSyncService(PortalSsoProperties properties,
                                    SysUserMapper sysUserMapper,
                                    SysRoleMapper sysRoleMapper,
                                    SysUserRoleMapper sysUserRoleMapper,
                                    PasswordEncoder passwordEncoder) {
        this.properties = properties;
        this.sysUserMapper = sysUserMapper;
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public LoginUser syncUser(PortalSsoTicketService.PortalSsoIdentity identity) {
        SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, identity.getUsername()));
        if (user == null) {
            user = createUser(identity);
        } else {
            updateProfile(user, identity);
            sysUserMapper.updateById(user);
        }
        if (identity.isPortalSystemAdmin()) {
            ensureRole(user.getId(), properties.getAdminRoleCode());
        }
        user.setLastLoginAt(LocalDateTime.now());
        sysUserMapper.updateById(user);

        List<String> roles = sysUserMapper.selectRoleCodesByUserId(user.getId());
        if (roles == null) {
            roles = Collections.emptyList();
        }
        return new LoginUser(user, roles);
    }

    private SysUser createUser(PortalSsoTicketService.PortalSsoIdentity identity) {
        SysUser user = new SysUser();
        user.setUsername(identity.getUsername());
        user.setRealName(StringUtils.hasText(identity.getDisplayName())
                ? identity.getDisplayName()
                : identity.getUsername());
        if (identity.getPortalUserId() != null) {
            user.setExternalId("portal:" + identity.getPortalUserId());
        }
        user.setAuthSource("PORTAL_SSO");
        user.setStatus(1);
        user.setPassword(passwordEncoder.encode(UUID.randomUUID().toString()));
        sysUserMapper.insert(user);
        bindRole(user.getId(), properties.getDefaultRoleCode());
        return user;
    }

    private void updateProfile(SysUser user, PortalSsoTicketService.PortalSsoIdentity identity) {
        if (StringUtils.hasText(identity.getDisplayName())) {
            user.setRealName(identity.getDisplayName());
        }
        if (!StringUtils.hasText(user.getAuthSource()) || "LOCAL".equals(user.getAuthSource())) {
            user.setAuthSource("PORTAL_SSO");
        }
        if (!StringUtils.hasText(user.getExternalId()) && identity.getPortalUserId() != null) {
            user.setExternalId("portal:" + identity.getPortalUserId());
        }
    }

    private void ensureRole(Long userId, String roleCode) {
        List<String> roles = sysUserMapper.selectRoleCodesByUserId(userId);
        if (roles != null && (roles.contains(roleCode) || roles.contains("SYSTEM_ADMIN") || roles.contains("PLATFORM_ADMIN"))) {
            return;
        }
        bindRole(userId, roleCode);
    }

    private void bindRole(Long userId, String roleCode) {
        SysRole role = sysRoleMapper.selectOne(new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getRoleCode, roleCode)
                .eq(SysRole::getStatus, 1));
        if (role == null) {
            throw new BusinessException("角色不存在: " + roleCode);
        }
        Long count = sysUserRoleMapper.selectCount(new LambdaQueryWrapper<SysUserRole>()
                .eq(SysUserRole::getUserId, userId)
                .eq(SysUserRole::getRoleId, role.getId()));
        if (count == null || count == 0) {
            SysUserRole ur = new SysUserRole();
            ur.setUserId(userId);
            ur.setRoleId(role.getId());
            sysUserRoleMapper.insert(ur);
        }
    }
}
