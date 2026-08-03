package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.SysDict;
import com.assessment.service.SysDictService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/system/dicts")
public class SysDictController {

    private final SysDictService sysDictService;

    public SysDictController(SysDictService sysDictService) {
        this.sysDictService = sysDictService;
    }

    @GetMapping
    public Result<Page<SysDict>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String dictType,
            @RequestParam(required = false) String keyword) {
        return Result.ok(sysDictService.page(page, size, dictType, keyword));
    }

    @GetMapping("/types")
    public Result<List<String>> types() {
        return Result.ok(sysDictService.listTypes());
    }

    @GetMapping("/all")
    public Result<Map<String, Map<String, String>>> all() {
        return Result.ok(sysDictService.allEnabledMaps());
    }

    @GetMapping("/{id}")
    public Result<SysDict> get(@PathVariable Long id) {
        return Result.ok(sysDictService.getById(id));
    }

    @PostMapping
    public Result<SysDict> create(@RequestBody SysDict dict) {
        return Result.ok(sysDictService.create(dict));
    }

    @PutMapping("/{id}")
    public Result<SysDict> update(@PathVariable Long id, @RequestBody SysDict dict) {
        return Result.ok(sysDictService.update(id, dict));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        sysDictService.delete(id);
        return Result.ok();
    }
}
