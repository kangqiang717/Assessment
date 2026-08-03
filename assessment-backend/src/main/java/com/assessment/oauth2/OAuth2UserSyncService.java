package com.assessment.oauth2;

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
public class OAuth2UserSyncService {

    private final OAuth2Properties oauth2Properties;
    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;
    private final PasswordEncoder passwordEncoder;

    public OAuth2UserSyncService(OAuth2Properties oauth2Properties,
                                 SysUserMapper sysUserMapper,
                                 SysRoleMapper sysRoleMapper,
                                 SysUserRoleMapper sysUserRoleMapper,
                                 PasswordEncoder passwordEncoder) {
        this.oauth2Properties = oauth2Properties;
        this.sysUserMapper = sysUserMapper;
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public LoginUser syncUser(OAuth2UserInfo userInfo) {
        SysUser user = findExisting(userInfo);
        if (user == null) {
            user = createUser(userInfo);
        } else {
            updateProfileFromOAuth(user, userInfo);
            sysUserMapper.updateById(user);
        }
        user.setLastLoginAt(LocalDateTime.now());
        sysUserMapper.updateById(user);

        List<String> roles = sysUserMapper.selectRoleCodesByUserId(user.getId());
        if (roles == null) {
            roles = Collections.emptyList();
        }
        return new LoginUser(user, roles);
    }

    private SysUser findExisting(OAuth2UserInfo userInfo) {
        if (StringUtils.hasText(userInfo.getId())) {
            SysUser byExternal = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getExternalId, userInfo.getId()));
            if (byExternal != null) {
                return byExternal;
            }
        }
        if (StringUtils.hasText(userInfo.getLoginName())) {
            return sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getUsername, userInfo.getLoginName()));
        }
        return null;
    }

    private SysUser createUser(OAuth2UserInfo userInfo) {
        SysUser user = new SysUser();
        user.setUsername(userInfo.getLoginName());
        user.setRealName(StringUtils.hasText(userInfo.getName()) ? userInfo.getName() : userInfo.getLoginName());
        user.setPhone(userInfo.getMobile());
        user.setDeptName(userInfo.getOrgName());
        user.setExternalId(userInfo.getId());
        user.setAuthSource("OAUTH2");
        user.setStatus(1);
        user.setPassword(passwordEncoder.encode(UUID.randomUUID().toString()));
        sysUserMapper.insert(user);
        bindDefaultRole(user.getId());
        return user;
    }

    private void updateProfileFromOAuth(SysUser user, OAuth2UserInfo userInfo) {
        if (!StringUtils.hasText(user.getExternalId()) && StringUtils.hasText(userInfo.getId())) {
            user.setExternalId(userInfo.getId());
        }
        if (!"OAUTH2".equals(user.getAuthSource())) {
            user.setAuthSource("OAUTH2");
        }
        if (StringUtils.hasText(userInfo.getName())) {
            user.setRealName(userInfo.getName());
        }
        if (StringUtils.hasText(userInfo.getMobile())) {
            user.setPhone(userInfo.getMobile());
        }
        if (StringUtils.hasText(userInfo.getOrgName())) {
            user.setDeptName(userInfo.getOrgName());
        }
    }

    private void bindDefaultRole(Long userId) {
        SysRole role = sysRoleMapper.selectOne(new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getRoleCode, oauth2Properties.getDefaultRoleCode())
                .eq(SysRole::getStatus, 1));
        if (role == null) {
            throw new BusinessException("默认角色不存在: " + oauth2Properties.getDefaultRoleCode());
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
