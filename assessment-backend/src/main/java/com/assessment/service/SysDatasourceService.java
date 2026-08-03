package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.datasource.DbType;
import com.assessment.datasource.JdbcConnectionHelper;
import com.assessment.dto.DbMetadataVO;
import com.assessment.dto.DbTypeVO;
import com.assessment.entity.SysDatasource;
import com.assessment.mapper.SysDatasourceMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class SysDatasourceService {

    private static final String MASK = "********";

    private final SysDatasourceMapper sysDatasourceMapper;

    public SysDatasourceService(SysDatasourceMapper sysDatasourceMapper) {
        this.sysDatasourceMapper = sysDatasourceMapper;
    }

    public List<DbTypeVO> listDbTypes() {
        return Arrays.stream(DbType.values()).map(t -> {
            DbTypeVO vo = new DbTypeVO();
            vo.setCode(t.name());
            vo.setLabel(t.getLabel());
            vo.setDefaultPort(t.getDefaultPort());
            vo.setDriverClass(t.getDriverClass());
            return vo;
        }).collect(Collectors.toList());
    }

    public Page<SysDatasource> page(long page, long size, String keyword, String dbType) {
        LambdaQueryWrapper<SysDatasource> qw = new LambdaQueryWrapper<SysDatasource>()
                .orderByDesc(SysDatasource::getUpdatedAt);
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(SysDatasource::getName, keyword)
                    .or().like(SysDatasource::getHost, keyword));
        }
        if (StringUtils.hasText(dbType)) {
            qw.eq(SysDatasource::getDbType, dbType);
        }
        Page<SysDatasource> result = sysDatasourceMapper.selectPage(new Page<>(page, size), qw);
        result.getRecords().forEach(this::maskPassword);
        return result;
    }

    public SysDatasource getById(Long id) {
        SysDatasource ds = sysDatasourceMapper.selectById(id);
        if (ds == null) {
            throw new BusinessException("数据源不存在");
        }
        maskPassword(ds);
        return ds;
    }

    public SysDatasource create(SysDatasource ds) {
        validate(ds);
        applyDefaults(ds);
        sysDatasourceMapper.insert(ds);
        maskPassword(ds);
        return ds;
    }

    public SysDatasource update(Long id, SysDatasource input) {
        SysDatasource existing = sysDatasourceMapper.selectById(id);
        if (existing == null) {
            throw new BusinessException("数据源不存在");
        }
        validate(input);
        input.setId(id);
        if (!StringUtils.hasText(input.getPassword()) || MASK.equals(input.getPassword())) {
            input.setPassword(existing.getPassword());
        }
        applyDefaults(input);
        sysDatasourceMapper.updateById(input);
        maskPassword(input);
        return input;
    }

    public void delete(Long id) {
        if (sysDatasourceMapper.selectById(id) == null) {
            throw new BusinessException("数据源不存在");
        }
        sysDatasourceMapper.deleteById(id);
    }

    public void testById(Long id) {
        SysDatasource ds = requireWithPassword(id);
        JdbcConnectionHelper.testConnection(ds);
    }

    public void testConfig(SysDatasource ds) {
        validateForTest(ds);
        if (ds.getId() != null && (!StringUtils.hasText(ds.getPassword()) || MASK.equals(ds.getPassword()))) {
            SysDatasource existing = sysDatasourceMapper.selectById(ds.getId());
            if (existing != null) {
                ds.setPassword(existing.getPassword());
            }
        }
        applyDefaults(ds);
        JdbcConnectionHelper.testConnection(ds);
    }

    public DbMetadataVO metadata(Long id, String catalog, String schema, String table) {
        SysDatasource ds = requireWithPassword(id);
        return JdbcConnectionHelper.loadMetadata(ds, catalog, schema, table);
    }

    private SysDatasource requireWithPassword(Long id) {
        SysDatasource ds = sysDatasourceMapper.selectById(id);
        if (ds == null) {
            throw new BusinessException("数据源不存在");
        }
        return ds;
    }

    private void validate(SysDatasource ds) {
        if (!StringUtils.hasText(ds.getName())) {
            throw new BusinessException("请输入数据源名称");
        }
        if (!DbType.of(ds.getDbType()).isPresent()) {
            throw new BusinessException("请选择有效的数据库类型");
        }
        if (!StringUtils.hasText(ds.getHost())) {
            throw new BusinessException("请输入主机地址");
        }
        if (!StringUtils.hasText(ds.getUsername())) {
            throw new BusinessException("请输入用户名");
        }
        if (ds.getId() == null && !StringUtils.hasText(ds.getPassword())) {
            throw new BusinessException("请输入密码");
        }
    }

    private void validateForTest(SysDatasource ds) {
        if (!DbType.of(ds.getDbType()).isPresent()) {
            throw new BusinessException("请选择有效的数据库类型");
        }
        if (!StringUtils.hasText(ds.getHost())) {
            throw new BusinessException("请输入主机地址");
        }
        if (!StringUtils.hasText(ds.getUsername())) {
            throw new BusinessException("请输入用户名");
        }
    }

    private void applyDefaults(SysDatasource ds) {
        DbType type = DbType.of(ds.getDbType()).orElse(null);
        if (type != null && (ds.getPort() == null || ds.getPort() <= 0)) {
            ds.setPort(type.getDefaultPort());
        }
        if (ds.getStatus() == null) {
            ds.setStatus(1);
        }
    }

    private void maskPassword(SysDatasource ds) {
        if (ds != null && StringUtils.hasText(ds.getPassword())) {
            ds.setPassword(MASK);
            ds.setPasswordMasked(true);
        }
    }
}
