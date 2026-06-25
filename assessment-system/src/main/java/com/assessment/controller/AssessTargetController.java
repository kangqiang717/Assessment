package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.TargetTreeNode;
import com.assessment.entity.AssessTarget;
import com.assessment.service.AssessTargetService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/targets")
public class AssessTargetController {

    private final AssessTargetService assessTargetService;

    public AssessTargetController(AssessTargetService assessTargetService) {
        this.assessTargetService = assessTargetService;
    }

    @GetMapping("/tree")
    public Result<List<TargetTreeNode>> tree(
            @RequestParam(required = false) String targetName,
            @RequestParam(required = false) Integer status) {
        return Result.ok(assessTargetService.tree(targetName, status));
    }

    @GetMapping("/options")
    public Result<List<AssessTarget>> options() {
        return Result.ok(assessTargetService.listEnabled());
    }

    @GetMapping("/{id}")
    public Result<AssessTarget> get(@PathVariable Long id) {
        return Result.ok(assessTargetService.getById(id));
    }

    @PostMapping
    public Result<AssessTarget> create(@RequestBody AssessTarget target) {
        return Result.ok(assessTargetService.create(target));
    }

    @PutMapping("/{id}")
    public Result<AssessTarget> update(@PathVariable Long id, @RequestBody AssessTarget target) {
        return Result.ok(assessTargetService.update(id, target));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessTargetService.delete(id);
        return Result.ok();
    }
}
