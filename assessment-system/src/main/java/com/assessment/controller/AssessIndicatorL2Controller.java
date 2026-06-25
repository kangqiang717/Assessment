package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AssessIndicatorL2VO;
import com.assessment.entity.AssessIndicatorL2;
import com.assessment.service.AssessIndicatorL2Service;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletResponse;

@RestController
@RequestMapping("/api/admin/indicator-l2")
public class AssessIndicatorL2Controller {

    private final AssessIndicatorL2Service assessIndicatorL2Service;

    public AssessIndicatorL2Controller(AssessIndicatorL2Service assessIndicatorL2Service) {
        this.assessIndicatorL2Service = assessIndicatorL2Service;
    }

    @GetMapping
    public Result<Page<AssessIndicatorL2VO>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String indicatorName,
            @RequestParam(required = false) Long l1Id,
            @RequestParam(required = false) String subjectName) {
        return Result.ok(assessIndicatorL2Service.page(page, size, indicatorName, l1Id, subjectName));
    }

    @GetMapping("/{id}")
    public Result<AssessIndicatorL2VO> get(@PathVariable Long id) {
        return Result.ok(assessIndicatorL2Service.getVo(id));
    }

    @PostMapping
    public Result<AssessIndicatorL2VO> create(@RequestBody AssessIndicatorL2 item) {
        return Result.ok(assessIndicatorL2Service.create(item));
    }

    @PutMapping("/{id}")
    public Result<AssessIndicatorL2VO> update(@PathVariable Long id, @RequestBody AssessIndicatorL2 item) {
        return Result.ok(assessIndicatorL2Service.update(id, item));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessIndicatorL2Service.delete(id);
        return Result.ok();
    }

    @GetMapping("/export")
    public void export(HttpServletResponse response,
                       @RequestParam(required = false) String indicatorName,
                       @RequestParam(required = false) Long l1Id,
                       @RequestParam(required = false) String subjectName) throws Exception {
        assessIndicatorL2Service.exportExcel(response, indicatorName, l1Id, subjectName);
    }
}
