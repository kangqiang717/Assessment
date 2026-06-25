package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.MenuTreeNode;
import com.assessment.entity.SysPermission;
import com.assessment.security.LoginUser;
import com.assessment.service.SysPermissionService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.List;

@RestController
@RequestMapping("/api/system/menus")
public class SysMenuController {

    private final SysPermissionService sysPermissionService;

    public SysMenuController(SysPermissionService sysPermissionService) {
        this.sysPermissionService = sysPermissionService;
    }

    @GetMapping("/nav")
    public Result<List<MenuTreeNode>> nav(@AuthenticationPrincipal LoginUser loginUser) {
        if (loginUser == null) {
            return Result.ok(Collections.emptyList());
        }
        return Result.ok(sysPermissionService.navForUser(
                loginUser.getUser().getId(), loginUser.getRoleCodes()));
    }

    @GetMapping("/tree")
    public Result<List<MenuTreeNode>> tree(
            @RequestParam(required = false) String permName,
            @RequestParam(required = false) Integer status) {
        return Result.ok(sysPermissionService.tree(permName, status));
    }

    @PostMapping("/sync")
    public Result<Integer> syncFromLayout() {
        return Result.ok(sysPermissionService.syncFromLayout());
    }

    @GetMapping("/{id:\\d+}")
    public Result<SysPermission> get(@PathVariable Long id) {
        return Result.ok(sysPermissionService.getById(id));
    }

    @PostMapping
    public Result<SysPermission> create(@RequestBody SysPermission perm) {
        return Result.ok(sysPermissionService.create(perm));
    }

    @PutMapping("/{id:\\d+}")
    public Result<SysPermission> update(@PathVariable Long id, @RequestBody SysPermission perm) {
        return Result.ok(sysPermissionService.update(id, perm));
    }

    @DeleteMapping("/{id:\\d+}")
    public Result<Void> delete(@PathVariable Long id) {
        sysPermissionService.delete(id);
        return Result.ok();
    }
}
