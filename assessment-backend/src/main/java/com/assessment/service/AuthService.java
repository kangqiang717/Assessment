package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.AuthConfigResponse;
import com.assessment.dto.ChangePasswordRequest;
import com.assessment.dto.LoginRequest;
import com.assessment.dto.LoginResponse;
import com.assessment.dto.ProfileUpdateRequest;
import com.assessment.entity.SysUser;
import com.assessment.mapper.SysUserMapper;
import com.assessment.security.JwtUtil;
import com.assessment.oauth2.OAuth2Properties;
import com.assessment.security.LoginUser;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final JwtUtil jwtUtil;
    private final SysUserMapper sysUserMapper;
    private final PasswordEncoder passwordEncoder;
    private final OAuth2Properties oauth2Properties;

    public AuthService(AuthenticationManager authenticationManager,
                       JwtUtil jwtUtil,
                       SysUserMapper sysUserMapper,
                       PasswordEncoder passwordEncoder,
                       OAuth2Properties oauth2Properties) {
        this.authenticationManager = authenticationManager;
        this.jwtUtil = jwtUtil;
        this.sysUserMapper = sysUserMapper;
        this.passwordEncoder = passwordEncoder;
        this.oauth2Properties = oauth2Properties;
    }

    public LoginResponse login(LoginRequest request) {
        if (oauth2Properties.isEnabled()) {
            if (!oauth2Properties.isLocalLoginEnabled()) {
                throw new BusinessException(403, "请使用统一身份认证登录");
            }
            SysUser existing = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getUsername, request.getUsername()));
            if (existing != null) {
                List<String> roles = sysUserMapper.selectRoleCodesByUserId(existing.getId());
                boolean isAdmin = roles != null && roles.contains("SYSTEM_ADMIN");
                if (!isAdmin) {
                    throw new BusinessException(403, "请使用统一身份认证登录");
                }
            }
        }

        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getUsername(), request.getPassword()));
        LoginUser loginUser = (LoginUser) authentication.getPrincipal();
        SysUser user = loginUser.getUser();

        user.setLastLoginAt(LocalDateTime.now());
        sysUserMapper.updateById(user);

        return buildLoginResponse(loginUser);
    }

    public LoginResponse buildLoginResponse(LoginUser loginUser) {
        SysUser user = loginUser.getUser();
        LoginResponse response = new LoginResponse();
        response.setToken(jwtUtil.generateToken(user.getId(), user.getUsername()));
        response.setUserId(user.getId());
        response.setUsername(user.getUsername());
        response.setRealName(user.getRealName());
        response.setRoles(loginUser.getRoleCodes());
        return response;
    }

    public AuthConfigResponse authConfig() {
        AuthConfigResponse config = new AuthConfigResponse();
        config.setOauth2Enabled(oauth2Properties.isEnabled());
        config.setLocalLoginEnabled(oauth2Properties.isLocalLoginEnabled());
        return config;
    }

    public SysUser currentUser(String username) {
        SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, username));
        if (user == null) {
            throw new BusinessException(401, "用户不存在");
        }
        user.setPassword(null);
        return user;
    }

    public SysUser updateProfile(String username, ProfileUpdateRequest request) {
        SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, username));
        if (user == null) {
            throw new BusinessException(401, "用户不存在");
        }
        if (request.getEmail() != null && !request.getEmail().isEmpty()) {
            String email = request.getEmail().trim();
            if (!email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
                throw new BusinessException("邮箱格式不正确");
            }
            user.setEmail(email);
        }
        if (request.getPhone() != null && !request.getPhone().isEmpty()) {
            String phone = request.getPhone().trim();
            if (!phone.matches("^1[3-9]\\d{9}$")) {
                throw new BusinessException("手机号格式不正确");
            }
            user.setPhone(phone);
        }
        if (request.getRealName() != null) {
            user.setRealName(request.getRealName().trim());
        }
        if (request.getPosition() != null) {
            user.setPosition(request.getPosition().trim());
        }
        sysUserMapper.updateById(user);
        user.setPassword(null);
        return user;
    }

    public void changePassword(String username, ChangePasswordRequest request) {
        SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, username));
        if (user == null) {
            throw new BusinessException(401, "用户不存在");
        }
        if (!passwordEncoder.matches(request.getOldPassword(), user.getPassword())) {
            throw new BusinessException("原密码不正确");
        }
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        sysUserMapper.updateById(user);
    }
}
