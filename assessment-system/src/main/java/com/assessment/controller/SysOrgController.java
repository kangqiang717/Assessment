package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.OrgTreeNode;
import com.assessment.entity.SysOrg;
import com.assessment.service.SysOrgService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import java.util.List;

@RestController
@RequestMapping("/api/system/orgs")
public class SysOrgController {

    private final SysOrgService sysOrgService;

    public SysOrgController(SysOrgService sysOrgService) {
        this.sysOrgService = sysOrgService;
    }

    @GetMapping("/tree")
    public Result<List<OrgTreeNode>> tree() {
        return Result.ok(sysOrgService.tree());
    }

    @GetMapping
    public Result<Page<SysOrg>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) Long parentId,
            @RequestParam(required = false) String keyword) {
        return Result.ok(sysOrgService.page(page, size, parentId, keyword));
    }

    @GetMapping("/{id}")
    public Result<SysOrg> get(@PathVariable Long id) {
        return Result.ok(sysOrgService.getById(id));
    }

    @PostMapping
    public Result<SysOrg> create(@RequestBody SysOrg org) {
        return Result.ok(sysOrgService.create(org));
    }

    @PutMapping("/{id}")
    public Result<SysOrg> update(@PathVariable Long id, @RequestBody SysOrg org) {
        return Result.ok(sysOrgService.update(id, org));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        sysOrgService.delete(id);
        return Result.ok();
    }

    @GetMapping("/export")
    public void export(HttpServletResponse response) throws Exception {
        sysOrgService.exportExcel(response);
    }

    @PostMapping("/import")
    public Result<Integer> importFile(@RequestParam("file") MultipartFile file) throws Exception {
        return Result.ok(sysOrgService.importExcel(file));
    }
}
