package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AssignIdsRequest;
import com.assessment.dto.SysUserSaveRequest;
import com.assessment.dto.SysUserVO;
import com.assessment.service.SysUserService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;

@RestController
@RequestMapping("/api/system/users")
public class SysUserController {

    private final SysUserService sysUserService;

    public SysUserController(SysUserService sysUserService) {
        this.sysUserService = sysUserService;
    }

    @GetMapping
    public Result<Page<SysUserVO>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) Long orgId,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Integer status) {
        return Result.ok(sysUserService.page(page, size, orgId, keyword, status));
    }

    @GetMapping("/{id}")
    public Result<SysUserVO> get(@PathVariable Long id) {
        return Result.ok(sysUserService.getVo(id));
    }

    @PostMapping
    public Result<SysUserVO> create(@RequestBody SysUserSaveRequest request) {
        return Result.ok(sysUserService.create(request));
    }

    @PutMapping("/{id}")
    public Result<SysUserVO> update(@PathVariable Long id, @RequestBody SysUserSaveRequest request) {
        return Result.ok(sysUserService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        sysUserService.delete(id);
        return Result.ok();
    }

    @PutMapping("/{id}/status")
    public Result<Void> updateStatus(@PathVariable Long id, @RequestParam Integer status) {
        sysUserService.updateStatus(id, status);
        return Result.ok();
    }

    @PostMapping("/{id}/reset-password")
    public Result<Void> resetPassword(@PathVariable Long id) {
        sysUserService.resetPassword(id);
        return Result.ok();
    }

    @PutMapping("/{id}/roles")
    public Result<Void> assignRoles(@PathVariable Long id, @RequestBody AssignIdsRequest request) {
        sysUserService.assignRoles(id, request);
        return Result.ok();
    }

    @GetMapping("/export")
    public void export(HttpServletResponse response,
                       @RequestParam(required = false) Long orgId,
                       @RequestParam(required = false) String keyword,
                       @RequestParam(required = false) Integer status) throws Exception {
        sysUserService.exportExcel(response, orgId, keyword, status);
    }

    @PostMapping("/import")
    public Result<Integer> importFile(@RequestParam("file") MultipartFile file) throws Exception {
        return Result.ok(sysUserService.importExcel(file));
    }
}
