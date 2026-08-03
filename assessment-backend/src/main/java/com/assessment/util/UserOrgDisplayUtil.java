package com.assessment.util;

import com.assessment.entity.SysOrg;
import com.assessment.entity.SysUser;
import com.assessment.mapper.SysOrgMapper;
import org.springframework.util.StringUtils;

public final class UserOrgDisplayUtil {

    private UserOrgDisplayUtil() {
    }

    public static String resolveOrgName(SysUser user, SysOrgMapper sysOrgMapper) {
        if (user == null) {
            return "";
        }
        if (user.getOrgId() != null && sysOrgMapper != null) {
            SysOrg org = sysOrgMapper.selectById(user.getOrgId());
            if (org != null && StringUtils.hasText(org.getOrgName())) {
                return org.getOrgName();
            }
        }
        if (StringUtils.hasText(user.getDeptName())) {
            return user.getDeptName();
        }
        return StringUtils.hasText(user.getRealName()) ? user.getRealName() : user.getUsername();
    }
}
