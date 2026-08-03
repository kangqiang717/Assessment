package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AssignIdsRequest;
import com.assessment.entity.SysRole;
import com.assessment.service.SysRoleService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/system/roles")
public class SysRoleController {

    private final SysRoleService sysRoleService;

    public SysRoleController(SysRoleService sysRoleService) {
        this.sysRoleService = sysRoleService;
    }

    @GetMapping("/all")
    public Result<List<SysRole>> listAll() {
        return Result.ok(sysRoleService.listAll());
    }

    @GetMapping
    public Result<Page<SysRole>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String keyword) {
        return Result.ok(sysRoleService.page(page, size, keyword));
    }

    @GetMapping("/{id:\\d+}/permissions")
    public Result<List<Long>> permissionIds(@PathVariable Long id) {
        return Result.ok(sysRoleService.permissionIds(id));
    }

    @PutMapping("/{id:\\d+}/permissions")
    public Result<Void> assignPermissions(@PathVariable Long id, @RequestBody AssignIdsRequest request) {
        sysRoleService.assignPermissions(id, request);
        return Result.ok();
    }

    @GetMapping("/{id:\\d+}/users")
    public Result<List<Long>> userIds(@PathVariable Long id) {
        return Result.ok(sysRoleService.userIds(id));
    }

    @PutMapping("/{id:\\d+}/users")
    public Result<Void> assignUsers(@PathVariable Long id, @RequestBody AssignIdsRequest request) {
        sysRoleService.assignUsers(id, request);
        return Result.ok();
    }

    @GetMapping("/{id:\\d+}")
    public Result<SysRole> get(@PathVariable Long id) {
        return Result.ok(sysRoleService.getById(id));
    }

    @PostMapping
    public Result<SysRole> create(@RequestBody SysRole role) {
        return Result.ok(sysRoleService.create(role));
    }

    @PutMapping("/{id:\\d+}")
    public Result<SysRole> update(@PathVariable Long id, @RequestBody SysRole role) {
        return Result.ok(sysRoleService.update(id, role));
    }

    @DeleteMapping("/{id:\\d+}")
    public Result<Void> delete(@PathVariable Long id) {
        sysRoleService.delete(id);
        return Result.ok();
    }
}
