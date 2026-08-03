package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.SysDict;
import com.assessment.mapper.SysDictMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class SysDictService {

    private final SysDictMapper sysDictMapper;

    public SysDictService(SysDictMapper sysDictMapper) {
        this.sysDictMapper = sysDictMapper;
    }

    public Page<SysDict> page(long page, long size, String dictType, String keyword) {
        LambdaQueryWrapper<SysDict> qw = new LambdaQueryWrapper<SysDict>()
                .orderByAsc(SysDict::getDictType)
                .orderByAsc(SysDict::getSortOrder)
                .orderByAsc(SysDict::getId);
        if (StringUtils.hasText(dictType)) {
            qw.eq(SysDict::getDictType, dictType);
        }
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(SysDict::getDictCode, keyword).or().like(SysDict::getDictLabel, keyword));
        }
        return sysDictMapper.selectPage(new Page<>(page, size), qw);
    }

    public List<String> listTypes() {
        return sysDictMapper.selectList(new LambdaQueryWrapper<SysDict>()
                        .select(SysDict::getDictType)
                        .orderByAsc(SysDict::getDictType))
                .stream()
                .map(SysDict::getDictType)
                .filter(StringUtils::hasText)
                .distinct()
                .collect(Collectors.toList());
    }

    public Map<String, Map<String, String>> allEnabledMaps() {
        List<SysDict> list = sysDictMapper.selectList(new LambdaQueryWrapper<SysDict>()
                .eq(SysDict::getStatus, 1)
                .orderByAsc(SysDict::getDictType)
                .orderByAsc(SysDict::getSortOrder)
                .orderByAsc(SysDict::getId));
        Map<String, Map<String, String>> result = new LinkedHashMap<>();
        for (SysDict item : list) {
            result.computeIfAbsent(item.getDictType(), k -> new LinkedHashMap<>())
                    .put(item.getDictCode(), item.getDictLabel());
        }
        return result;
    }

    public SysDict getById(Long id) {
        SysDict dict = sysDictMapper.selectById(id);
        if (dict == null) {
            throw new BusinessException("字典项不存在");
        }
        return dict;
    }

    public SysDict create(SysDict dict) {
        validate(dict, null);
        if (dict.getStatus() == null) {
            dict.setStatus(1);
        }
        if (dict.getSortOrder() == null) {
            dict.setSortOrder(0);
        }
        sysDictMapper.insert(dict);
        return dict;
    }

    public SysDict update(Long id, SysDict dict) {
        getById(id);
        validate(dict, id);
        dict.setId(id);
        sysDictMapper.updateById(dict);
        return getById(id);
    }

    public void delete(Long id) {
        getById(id);
        sysDictMapper.deleteById(id);
    }

    private void validate(SysDict dict, Long excludeId) {
        if (!StringUtils.hasText(dict.getDictType())) {
            throw new BusinessException("字典类型不能为空");
        }
        if (!StringUtils.hasText(dict.getDictCode())) {
            throw new BusinessException("字典编码不能为空");
        }
        if (!StringUtils.hasText(dict.getDictLabel())) {
            throw new BusinessException("字典名称不能为空");
        }
        LambdaQueryWrapper<SysDict> qw = new LambdaQueryWrapper<SysDict>()
                .eq(SysDict::getDictType, dict.getDictType())
                .eq(SysDict::getDictCode, dict.getDictCode());
        if (excludeId != null) {
            qw.ne(SysDict::getId, excludeId);
        }
        if (sysDictMapper.selectCount(qw) > 0) {
            throw new BusinessException("同类型下字典编码已存在");
        }
    }
}
