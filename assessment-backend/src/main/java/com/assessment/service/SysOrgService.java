package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.dto.OrgTreeNode;
import com.assessment.entity.SysOrg;
import com.assessment.entity.SysUser;
import com.assessment.mapper.SysOrgMapper;
import com.assessment.mapper.SysUserMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import com.assessment.util.DictExcelUtil;
import com.assessment.util.ExcelUtil;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
@Service
public class SysOrgService {

    private final SysOrgMapper sysOrgMapper;
    private final SysUserMapper sysUserMapper;

    public SysOrgService(SysOrgMapper sysOrgMapper, SysUserMapper sysUserMapper) {
        this.sysOrgMapper = sysOrgMapper;
        this.sysUserMapper = sysUserMapper;
    }

    public List<OrgTreeNode> tree() {
        List<SysOrg> all = sysOrgMapper.selectList(new LambdaQueryWrapper<SysOrg>()
                .eq(SysOrg::getStatus, 1)
                .orderByAsc(SysOrg::getSortOrder)
                .orderByAsc(SysOrg::getId));
        Map<Long, OrgTreeNode> map = new LinkedHashMap<>();
        for (SysOrg org : all) {
            map.put(org.getId(), OrgTreeNode.from(org));
        }
        List<OrgTreeNode> roots = new ArrayList<>();
        for (OrgTreeNode node : map.values()) {
            if (node.getParentId() == null || node.getParentId() == 0) {
                roots.add(node);
            } else {
                OrgTreeNode parent = map.get(node.getParentId());
                if (parent != null) {
                    parent.getChildren().add(node);
                } else {
                    roots.add(node);
                }
            }
        }
        return roots;
    }

    public Page<SysOrg> page(long page, long size, Long parentId, String keyword) {
        LambdaQueryWrapper<SysOrg> qw = new LambdaQueryWrapper<SysOrg>()
                .orderByAsc(SysOrg::getSortOrder)
                .orderByDesc(SysOrg::getCreatedAt);
        if (parentId != null) {
            qw.eq(SysOrg::getParentId, parentId);
        }
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(SysOrg::getOrgName, keyword)
                    .or().like(SysOrg::getOrgCode, keyword)
                    .or().like(SysOrg::getCreditCode, keyword));
        }
        return sysOrgMapper.selectPage(new Page<>(page, size), qw);
    }

    public SysOrg getById(Long id) {
        SysOrg org = sysOrgMapper.selectById(id);
        if (org == null) {
            throw new BusinessException("组织机构不存在");
        }
        return org;
    }

    public SysOrg create(SysOrg org) {
        validateOrg(org, null);
        if (org.getParentId() == null) {
            org.setParentId(0L);
        }
        if (org.getStatus() == null) {
            org.setStatus(1);
        }
        if (org.getSortOrder() == null) {
            org.setSortOrder(0);
        }
        sysOrgMapper.insert(org);
        return org;
    }

    public SysOrg update(Long id, SysOrg org) {
        SysOrg existing = getById(id);
        validateOrg(org, id);
        Long parentId = org.getParentId() == null ? 0L : org.getParentId();
        validateParentChange(id, parentId);
        org.setId(id);
        org.setParentId(parentId);
        sysOrgMapper.updateById(org);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        Long childCount = sysOrgMapper.selectCount(new LambdaQueryWrapper<SysOrg>()
                .eq(SysOrg::getParentId, id));
        if (childCount != null && childCount > 0) {
            throw new BusinessException("存在下级机构，无法删除");
        }
        Long userCount = sysUserMapper.selectCount(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getOrgId, id));
        if (userCount != null && userCount > 0) {
            throw new BusinessException("机构下存在用户，无法删除");
        }
        sysOrgMapper.deleteById(id);
    }

    private static final String[] ORG_HEADERS = {
            "上级机构ID", "机构编码", "组织机构名称", "统一社会信用代码", "组织机构类型", "状态"
    };

    public void exportExcel(HttpServletResponse response) throws Exception {
        List<SysOrg> list = sysOrgMapper.selectList(new LambdaQueryWrapper<SysOrg>()
                .orderByAsc(SysOrg::getSortOrder));
        List<String[]> rows = new ArrayList<>();
        for (SysOrg org : list) {
            rows.add(new String[]{
                    String.valueOf(org.getParentId() == null ? 0 : org.getParentId()),
                    str(org.getOrgCode()),
                    str(org.getOrgName()),
                    str(org.getCreditCode()),
                    DictExcelUtil.orgTypeLabel(org.getOrgType()),
                    DictExcelUtil.enableStatusLabel(org.getStatus())
            });
        }
        ExcelUtil.writeXlsx(response, "组织机构.xlsx", ORG_HEADERS, rows);
    }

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
            if (cols.length < 4) {
                continue;
            }
            SysOrg org = new SysOrg();
            org.setParentId(ExcelUtil.parseLongOrNull(ExcelUtil.col(cols, 0)));
            if (org.getParentId() == null) {
                org.setParentId(0L);
            }
            org.setOrgCode(ExcelUtil.col(cols, 1));
            org.setOrgName(ExcelUtil.col(cols, 2));
            org.setCreditCode(emptyToNull(ExcelUtil.col(cols, 3)));
            org.setOrgType(DictExcelUtil.orgTypeCode(ExcelUtil.col(cols, 4)));
            String statusCol = ExcelUtil.col(cols, 5);
            org.setStatus(StringUtils.hasText(statusCol) ? DictExcelUtil.enableStatusCode(statusCol) : 1);
            org.setSortOrder(0);
            SysOrg existing = sysOrgMapper.selectOne(new LambdaQueryWrapper<SysOrg>()
                    .eq(SysOrg::getOrgCode, org.getOrgCode()));
            if (existing != null) {
                org.setId(existing.getId());
                validateOrg(org, existing.getId());
                sysOrgMapper.updateById(org);
            } else {
                create(org);
            }
            count++;
        }
        return count;
    }

    private static String str(String value) {
        return value == null ? "" : value;
    }

    private void validateParentChange(Long orgId, Long parentId) {
        if (parentId == null || parentId == 0) {
            return;
        }
        if (parentId.equals(orgId)) {
            throw new BusinessException("上级机构不能选择自身");
        }
        getById(parentId);
        Long cursor = parentId;
        while (cursor != null && cursor != 0) {
            if (cursor.equals(orgId)) {
                throw new BusinessException("上级机构不能选择下级机构");
            }
            SysOrg parent = sysOrgMapper.selectById(cursor);
            if (parent == null) {
                break;
            }
            cursor = parent.getParentId();
        }
    }

    private void validateOrg(SysOrg org, Long excludeId) {
        if (!StringUtils.hasText(org.getOrgName())) {
            throw new BusinessException("组织机构名称不能为空");
        }
        if (!StringUtils.hasText(org.getOrgType())) {
            throw new BusinessException("组织机构类型不能为空");
        }
        if (!StringUtils.hasText(org.getOrgCode())) {
            throw new BusinessException("机构编码不能为空");
        }
        LambdaQueryWrapper<SysOrg> qw = new LambdaQueryWrapper<SysOrg>()
                .eq(SysOrg::getOrgCode, org.getOrgCode());
        if (excludeId != null) {
            qw.ne(SysOrg::getId, excludeId);
        }
        if (sysOrgMapper.selectCount(qw) > 0) {
            throw new BusinessException("机构编码已存在");
        }
        if (StringUtils.hasText(org.getCreditCode()) && !org.getCreditCode().matches(
                "^[0-9A-HJ-NPQRTUWXY]{2}\\d{6}[0-9A-HJ-NPQRTUWXY]{10}$")) {
            throw new BusinessException("统一社会信用代码格式不正确（18位）");
        }
    }

    private static String emptyToNull(String value) {
        return StringUtils.hasText(value) ? value : null;
    }
}
