package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessSubject;
import com.assessment.mapper.AssessSubjectMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/subjects")
public class AssessSubjectController {

    private final AssessSubjectMapper assessSubjectMapper;

    public AssessSubjectController(AssessSubjectMapper assessSubjectMapper) {
        this.assessSubjectMapper = assessSubjectMapper;
    }

    @GetMapping
    public Result<Page<AssessSubject>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String subjectType,
            @RequestParam(required = false) String keyword) {
        LambdaQueryWrapper<AssessSubject> qw = new LambdaQueryWrapper<AssessSubject>()
                .orderByAsc(AssessSubject::getSortOrder);
        if (StringUtils.hasText(subjectType)) {
            qw.eq(AssessSubject::getSubjectType, subjectType);
        }
        if (StringUtils.hasText(keyword)) {
            qw.and(w -> w.like(AssessSubject::getSubjectName, keyword)
                    .or().like(AssessSubject::getSubjectCode, keyword));
        }
        return Result.ok(assessSubjectMapper.selectPage(new Page<AssessSubject>(page, size), qw));
    }

    @GetMapping("/{id}")
    public Result<AssessSubject> get(@PathVariable Long id) {
        return Result.ok(assessSubjectMapper.selectById(id));
    }

    @PostMapping
    public Result<AssessSubject> create(@RequestBody AssessSubject subject) {
        assessSubjectMapper.insert(subject);
        return Result.ok(subject);
    }

    @PutMapping("/{id}")
    public Result<AssessSubject> update(@PathVariable Long id, @RequestBody AssessSubject subject) {
        subject.setId(id);
        assessSubjectMapper.updateById(subject);
        return Result.ok(assessSubjectMapper.selectById(id));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessSubjectMapper.deleteById(id);
        return Result.ok();
    }
}
