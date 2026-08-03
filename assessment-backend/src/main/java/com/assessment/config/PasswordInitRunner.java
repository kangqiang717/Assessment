package com.assessment.config;

import com.assessment.entity.SysUser;
import com.assessment.mapper.SysUserMapper;
import com.assessment.service.SysUserService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * 确保演示账号密码为 Qaz@123#（与系统默认密码一致）
 */
@Component
public class PasswordInitRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(PasswordInitRunner.class);
    private static final String DEMO_PASSWORD = SysUserService.DEFAULT_PASSWORD;

    private final SysUserMapper sysUserMapper;
    private final PasswordEncoder passwordEncoder;

    public PasswordInitRunner(SysUserMapper sysUserMapper, PasswordEncoder passwordEncoder) {
        this.sysUserMapper = sysUserMapper;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(ApplicationArguments args) {
        for (String username : new String[]{"admin", "assess", "dept1"}) {
            SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getUsername, username));
            if (user != null && !passwordEncoder.matches(DEMO_PASSWORD, user.getPassword())) {
                user.setPassword(passwordEncoder.encode(DEMO_PASSWORD));
                sysUserMapper.updateById(user);
                log.info("已同步演示账号密码: {}", username);
            }
        }
    }
}
