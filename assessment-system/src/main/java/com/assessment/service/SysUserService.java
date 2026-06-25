package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.AssignIdsRequest;
import com.assessment.dto.SysUserSaveRequest;
import com.assessment.dto.SysUserVO;
import com.assessment.entity.SysOrg;
import com.assessment.entity.SysRole;
import com.assessment.entity.SysUser;
import com.assessment.entity.SysUserRole;
import com.assessment.mapper.SysOrgMapper;
import com.assessment.mapper.SysRoleMapper;
import com.assessment.mapper.SysUserMapper;
import com.assessment.mapper.SysUserRoleMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.assessment.util.ExcelUtil;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
public class SysUserService {

    public static final String DEFAULT_PASSWORD = "Qaz@123#";
    private static final Pattern USERNAME_PATTERN = Pattern.compile("^[a-zA-Z0-9_@.\\-]+$");

    private final SysUserMapper sysUserMapper;
    private final SysOrgMapper sysOrgMapper;
    private final SysRoleMapper sysRoleMapper;
    private final SysUserRoleMapper sysUserRoleMapper;
    private final PasswordEncoder passwordEncoder;

    public SysUserService(SysUserMapper sysUserMapper,
                          SysOrgMapper sysOrgMapper,
                          SysRoleMapper sysRoleMapper,
                          SysUserRoleMapper sysUserRoleMapper,
                          PasswordEncoder passwordEncoder) {
        this.sysUserMapper = sysUserMapper;
        this.sysOrgMapper = sysOrgMapper;
        this.sysRoleMapper = sysRoleMapper;
        this.sysUserRoleMapper = sysUserRoleMapper;
        this.passwordEncoder = passwordEncoder;
    }

    public Page<SysUserVO> page(long page, long size, Long orgId, String keyword, Integer status) {
        Page<SysUser> userPage = sysUserMapper.selectPage(new Page<>(page, size), buildUserQuery(orgId, keyword, status));
        Page<SysUserVO> voPage = new Page<>(page, size, userPage.getTotal());
        voPage.setRecords(userPage.getRecords().stream().map(this::toVo).collect(Collectors.toList()));
        return voPage;
    }

    public SysUserVO getVo(Long id) {
        SysUser user = getById(id);
        return toVo(user);
    }

    @Transactional
    public SysUserVO create(SysUserSaveRequest request) {
        validateUsername(request.getUsername());
        if (sysUserMapper.selectCount(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, request.getUsername())) > 0) {
            throw new BusinessException("用户名已存在");
        }
        SysUser user = toEntity(request);
        user.setPassword(passwordEncoder.encode(DEFAULT_PASSWORD));
        if (user.getStatus() == null) {
            user.setStatus(1);
        }
        fillDeptName(user);
        sysUserMapper.insert(user);
        saveUserRoles(user.getId(), request.getRoleIds());
        return getVo(user.getId());
    }

    @Transactional
    public SysUserVO update(Long id, SysUserSaveRequest request) {
        SysUser existing = getById(id);
        if (StringUtils.hasText(request.getUsername())
                && !request.getUsername().equals(existing.getUsername())) {
            validateUsername(request.getUsername());
            if (sysUserMapper.selectCount(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getUsername, request.getUsername())
                    .ne(SysUser::getId, id)) > 0) {
                throw new BusinessException("用户名已存在");
            }
            existing.setUsername(request.getUsername());
        }
        existing.setRealName(request.getRealName());
        existing.setPhone(request.getPhone());
        existing.setEmail(request.getEmail());
        existing.setOrgId(request.getOrgId());
        existing.setPosition(request.getPosition());
        if (request.getStatus() != null) {
            existing.setStatus(request.getStatus());
        }
        fillDeptName(existing);
        sysUserMapper.updateById(existing);
        if (request.getRoleIds() != null) {
            saveUserRoles(id, request.getRoleIds());
        }
        return getVo(id);
    }

    public void delete(Long id) {
        getById(id);
        sysUserRoleMapper.deleteByUserId(id);
        sysUserMapper.deleteById(id);
    }

    public void updateStatus(Long id, Integer status) {
        SysUser user = getById(id);
        user.setStatus(status);
        sysUserMapper.updateById(user);
    }

    public void resetPassword(Long id) {
        SysUser user = getById(id);
        user.setPassword(passwordEncoder.encode(DEFAULT_PASSWORD));
        sysUserMapper.updateById(user);
    }

    @Transactional
    public void assignRoles(Long userId, AssignIdsRequest request) {
        getById(userId);
        saveUserRoles(userId, request.getIds());
    }

    private SysUser getById(Long id) {
        SysUser user = sysUserMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        return user;
    }

    private void validateUsername(String username) {
        if (!StringUtils.hasText(username)) {
            throw new BusinessException("用户名不能为空");
        }
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            throw new BusinessException("用户名不能包含中文，仅支持字母、数字及 _ @ . -");
        }
    }

    private SysUser toEntity(SysUserSaveRequest request) {
        SysUser user = new SysUser();
        user.setUsername(request.getUsername());
        user.setRealName(request.getRealName());
        user.setPhone(request.getPhone());
        user.setEmail(request.getEmail());
        user.setOrgId(request.getOrgId());
        user.setPosition(request.getPosition());
        user.setStatus(request.getStatus());
        return user;
    }

    private void fillDeptName(SysUser user) {
        if (user.getOrgId() != null) {
            SysOrg org = sysOrgMapper.selectById(user.getOrgId());
            if (org != null) {
                user.setDeptName(org.getOrgName());
            }
        }
    }

    private void saveUserRoles(Long userId, List<Long> roleIds) {
        sysUserRoleMapper.deleteByUserId(userId);
        if (roleIds == null || roleIds.isEmpty()) {
            return;
        }
        for (Long roleId : roleIds) {
            SysUserRole ur = new SysUserRole();
            ur.setUserId(userId);
            ur.setRoleId(roleId);
            sysUserRoleMapper.insert(ur);
        }
    }

    private SysUserVO toVo(SysUser user) {
        SysUserVO vo = new SysUserVO();
        vo.setId(user.getId());
        vo.setUsername(user.getUsername());
        vo.setRealName(user.getRealName());
        vo.setPhone(user.getPhone());
        vo.setEmail(user.getEmail());
        vo.setOrgId(user.getOrgId());
        vo.setPosition(user.getPosition());
        vo.setDeptName(user.getDeptName());
        vo.setStatus(user.getStatus());
        vo.setLastLoginAt(user.getLastLoginAt());
        vo.setCreatedAt(user.getCreatedAt());
        if (user.getOrgId() != null) {
            SysOrg org = sysOrgMapper.selectById(user.getOrgId());
            if (org != null) {
                vo.setOrgName(org.getOrgName());
            }
        }
        List<Long> roleIds = sysUserRoleMapper.selectRoleIdsByUserId(user.getId());
        vo.setRoleIds(roleIds);
        List<String> roleNames = new ArrayList<>();
        if (roleIds != null) {
            for (Long roleId : roleIds) {
                SysRole role = sysRoleMapper.selectById(roleId);
                if (role != null) {
                    roleNames.add(role.getRoleName());
                }
            }
        }
        vo.setRoleNames(roleNames);
        return vo;
    }

    private static final String[] USER_HEADERS = {
            "用户账号", "姓名", "手机号", "邮箱", "机构编码", "职位", "状态", "角色编码"
    };

    public void exportExcel(HttpServletResponse response, Long orgId, String keyword, Integer status) throws Exception {
        List<SysUser> users = sysUserMapper.selectList(buildUserQuery(orgId, keyword, status));
        List<String[]> rows = new ArrayList<>();
        for (SysUser user : users) {
            String orgCode = "";
            if (user.getOrgId() != null) {
                SysOrg org = sysOrgMapper.selectById(user.getOrgId());
                if (org != null) {
                    orgCode = org.getOrgCode();
                }
            }
            List<String> codes = sysUserMapper.selectRoleCodesByUserId(user.getId());
            rows.add(new String[]{
                    str(user.getUsername()),
                    str(user.getRealName()),
                    str(user.getPhone()),
                    str(user.getEmail()),
                    orgCode,
                    str(user.getPosition()),
                    String.valueOf(user.getStatus() == null ? 1 : user.getStatus()),
                    codes == null ? "" : String.join(",", codes)
            });
        }
        ExcelUtil.writeXlsx(response, "用户列表.xlsx", USER_HEADERS, rows);
    }

    @Transactional
    public int importExcel(MultipartFile file) throws Exception {
        if (file == null || file.isEmpty()) {
            throw new BusinessException("请选择导入文件");
        }
        String name = file.getOriginalFilename();
        if (name == null || (!name.endsWith(".xlsx") && !name.endsWith(".xls"))) {
            throw new BusinessException("请上传 Excel 文件（.xlsx）");
        }
        int count = 0;
        for (String[] cols : ExcelUtil.readXlsxRows(file)) {
            String username = ExcelUtil.col(cols, 0);
            if (!StringUtils.hasText(username)) {
                continue;
            }
            validateUsername(username);
            String realName = ExcelUtil.col(cols, 1);
            if (!StringUtils.hasText(realName)) {
                throw new BusinessException("用户「" + username + "」姓名不能为空");
            }
            SysUser existing = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                    .eq(SysUser::getUsername, username));
            SysUserSaveRequest request = new SysUserSaveRequest();
            request.setUsername(username);
            request.setRealName(realName);
            request.setPhone(emptyToNull(ExcelUtil.col(cols, 2)));
            request.setEmail(emptyToNull(ExcelUtil.col(cols, 3)));
            String orgCode = ExcelUtil.col(cols, 4);
            if (StringUtils.hasText(orgCode)) {
                SysOrg org = sysOrgMapper.selectOne(new LambdaQueryWrapper<SysOrg>()
                        .eq(SysOrg::getOrgCode, orgCode));
                if (org == null) {
                    throw new BusinessException("机构编码不存在: " + orgCode);
                }
                request.setOrgId(org.getId());
            }
            request.setPosition(emptyToNull(ExcelUtil.col(cols, 5)));
            Integer st = ExcelUtil.parseIntOrNull(ExcelUtil.col(cols, 6));
            request.setStatus(st == null ? 1 : st);
            request.setRoleIds(resolveRoleIds(ExcelUtil.col(cols, 7)));
            if (existing != null) {
                request.setId(existing.getId());
                update(existing.getId(), request);
            } else {
                create(request);
            }
            count++;
        }
        return count;
    }

    private LambdaQueryWrapper<SysUser> buildUserQuery(Long orgId, String keyword, Integer status) {
        LambdaQueryWrapper<SysUser> qw = new LambdaQueryWrapper<SysUser>()
                .orderByDesc(SysUser::getCreatedAt);
        if (orgId != null) {
            qw.eq(SysUser::getOrgId, orgId);
        }
        if (status != null) {
            qw.eq(SysUser::getStatus, status);
        }
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(SysUser::getUsername, keyword)
                    .or().like(SysUser::getRealName, keyword)
                    .or().like(SysUser::getPhone, keyword));
        }
        return qw;
    }

    private List<Long> resolveRoleIds(String roleCodes) {
        if (!StringUtils.hasText(roleCodes)) {
            return new ArrayList<>();
        }
        List<Long> ids = new ArrayList<>();
        for (String code : roleCodes.split("[,，]")) {
            if (!StringUtils.hasText(code.trim())) {
                continue;
            }
            SysRole role = sysRoleMapper.selectOne(new LambdaQueryWrapper<SysRole>()
                    .eq(SysRole::getRoleCode, code.trim()));
            if (role == null) {
                throw new BusinessException("角色编码不存在: " + code.trim());
            }
            ids.add(role.getId());
        }
        return ids;
    }

    private static String str(String value) {
        return value == null ? "" : value;
    }

    private static String emptyToNull(String value) {
        return StringUtils.hasText(value) ? value : null;
    }
}
