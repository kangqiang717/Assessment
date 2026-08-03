package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.SqlPreviewRequest;
import com.assessment.dto.SqlPreviewResult;
import com.assessment.entity.AssessIndicator;
import com.assessment.service.AssessIndicatorService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/indicators")
public class AssessIndicatorController {

    private final AssessIndicatorService assessIndicatorService;

    public AssessIndicatorController(AssessIndicatorService assessIndicatorService) {
        this.assessIndicatorService = assessIndicatorService;
    }

    @GetMapping
    public Result<Page<AssessIndicator>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String indicatorType) {
        return Result.ok(assessIndicatorService.page(page, size, indicatorType));
    }

    @GetMapping("/{id}")
    public Result<AssessIndicator> get(@PathVariable Long id) {
        return Result.ok(assessIndicatorService.getById(id));
    }

    @PostMapping
    public Result<AssessIndicator> create(@RequestBody AssessIndicator indicator) {
        return Result.ok(assessIndicatorService.create(indicator));
    }

    @PutMapping("/{id}")
    public Result<AssessIndicator> update(@PathVariable Long id, @RequestBody AssessIndicator indicator) {
        return Result.ok(assessIndicatorService.update(id, indicator));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessIndicatorService.delete(id);
        return Result.ok();
    }

    @PostMapping("/sql-preview")
    public Result<SqlPreviewResult> sqlPreview(@RequestBody SqlPreviewRequest request) {
        return Result.ok(assessIndicatorService.previewSql(request));
    }
}
