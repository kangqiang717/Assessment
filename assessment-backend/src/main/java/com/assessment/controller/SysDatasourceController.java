package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.DbMetadataVO;
import com.assessment.dto.DbTypeVO;
import com.assessment.entity.SysDatasource;
import com.assessment.service.SysDatasourceService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/system/datasources")
public class SysDatasourceController {

    private final SysDatasourceService sysDatasourceService;

    public SysDatasourceController(SysDatasourceService sysDatasourceService) {
        this.sysDatasourceService = sysDatasourceService;
    }

    @GetMapping("/types")
    public Result<List<DbTypeVO>> types() {
        return Result.ok(sysDatasourceService.listDbTypes());
    }

    @GetMapping
    public Result<Page<SysDatasource>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String dbType) {
        return Result.ok(sysDatasourceService.page(page, size, keyword, dbType));
    }

    @GetMapping("/{id}")
    public Result<SysDatasource> get(@PathVariable Long id) {
        return Result.ok(sysDatasourceService.getById(id));
    }

    @PostMapping
    public Result<SysDatasource> create(@RequestBody SysDatasource ds) {
        return Result.ok(sysDatasourceService.create(ds));
    }

    @PutMapping("/{id}")
    public Result<SysDatasource> update(@PathVariable Long id, @RequestBody SysDatasource ds) {
        return Result.ok(sysDatasourceService.update(id, ds));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        sysDatasourceService.delete(id);
        return Result.ok();
    }

    @PostMapping("/test")
    public Result<String> testConfig(@RequestBody SysDatasource ds) {
        sysDatasourceService.testConfig(ds);
        return Result.ok("连接成功");
    }

    @PostMapping("/{id}/test")
    public Result<String> testById(@PathVariable Long id) {
        sysDatasourceService.testById(id);
        return Result.ok("连接成功");
    }

    @GetMapping("/{id}/metadata")
    public Result<DbMetadataVO> metadata(
            @PathVariable Long id,
            @RequestParam(required = false) String catalog,
            @RequestParam(required = false) String schema,
            @RequestParam(required = false) String table) {
        return Result.ok(sysDatasourceService.metadata(id, catalog, schema, table));
    }
}
