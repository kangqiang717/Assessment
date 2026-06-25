package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessResult;
import com.assessment.mapper.AssessResultMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/results")
public class AssessResultController {

    private final AssessResultMapper assessResultMapper;

    public AssessResultController(AssessResultMapper assessResultMapper) {
        this.assessResultMapper = assessResultMapper;
    }

    @GetMapping
    public Result<Page<AssessResult>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) Long periodId,
            @RequestParam(required = false) String evalType,
            @RequestParam(required = false) String publishStatus) {
        LambdaQueryWrapper<AssessResult> qw = new LambdaQueryWrapper<AssessResult>()
                .orderByAsc(AssessResult::getRankNo)
                .orderByDesc(AssessResult::getTotalScore);
        if (periodId != null) {
            qw.eq(AssessResult::getPeriodId, periodId);
        }
        if (StringUtils.hasText(evalType)) {
            qw.eq(AssessResult::getEvalType, evalType);
        }
        if (StringUtils.hasText(publishStatus)) {
            qw.eq(AssessResult::getPublishStatus, publishStatus);
        }
        return Result.ok(assessResultMapper.selectPage(new Page<AssessResult>(page, size), qw));
    }

    @GetMapping("/{id}")
    public Result<AssessResult> get(@PathVariable Long id) {
        return Result.ok(assessResultMapper.selectById(id));
    }
}
