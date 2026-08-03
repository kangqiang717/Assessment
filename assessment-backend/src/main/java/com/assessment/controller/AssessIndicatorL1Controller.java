package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessIndicatorL1;
import com.assessment.service.AssessIndicatorL1Service;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletResponse;

@RestController
@RequestMapping("/api/admin/indicator-l1")
public class AssessIndicatorL1Controller {

    private final AssessIndicatorL1Service assessIndicatorL1Service;

    public AssessIndicatorL1Controller(AssessIndicatorL1Service assessIndicatorL1Service) {
        this.assessIndicatorL1Service = assessIndicatorL1Service;
    }

    @GetMapping("/options")
    public Result<java.util.List<AssessIndicatorL1>> options(
            @RequestParam(required = false) String indicatorName) {
        return Result.ok(assessIndicatorL1Service.listAll(indicatorName));
    }

    @GetMapping
    public Result<Page<AssessIndicatorL1>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String indicatorName) {
        return Result.ok(assessIndicatorL1Service.page(page, size, indicatorName));
    }

    @GetMapping("/{id}")
    public Result<AssessIndicatorL1> get(@PathVariable Long id) {
        return Result.ok(assessIndicatorL1Service.getById(id));
    }

    @PostMapping
    public Result<AssessIndicatorL1> create(@RequestBody AssessIndicatorL1 item) {
        return Result.ok(assessIndicatorL1Service.create(item));
    }

    @PutMapping("/{id}")
    public Result<AssessIndicatorL1> update(@PathVariable Long id, @RequestBody AssessIndicatorL1 item) {
        return Result.ok(assessIndicatorL1Service.update(id, item));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessIndicatorL1Service.delete(id);
        return Result.ok();
    }

    @GetMapping("/export")
    public void export(HttpServletResponse response,
                       @RequestParam(required = false) String indicatorName) throws Exception {
        assessIndicatorL1Service.exportExcel(response, indicatorName);
    }
}
