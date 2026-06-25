package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessIndicatorL2Rule;
import com.assessment.service.AssessIndicatorL2RuleService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/indicator-l2/{l2Id}/rules")
public class AssessIndicatorL2RuleController {

    private final AssessIndicatorL2RuleService assessIndicatorL2RuleService;

    public AssessIndicatorL2RuleController(AssessIndicatorL2RuleService assessIndicatorL2RuleService) {
        this.assessIndicatorL2RuleService = assessIndicatorL2RuleService;
    }

    @GetMapping
    public Result<List<AssessIndicatorL2Rule>> list(@PathVariable Long l2Id) {
        return Result.ok(assessIndicatorL2RuleService.listByL2Id(l2Id));
    }

    @PostMapping
    public Result<AssessIndicatorL2Rule> create(@PathVariable Long l2Id, @RequestBody AssessIndicatorL2Rule rule) {
        return Result.ok(assessIndicatorL2RuleService.create(l2Id, rule));
    }

    @PutMapping("/{ruleId}")
    public Result<AssessIndicatorL2Rule> update(@PathVariable Long l2Id, @PathVariable Long ruleId,
                                                @RequestBody AssessIndicatorL2Rule rule) {
        return Result.ok(assessIndicatorL2RuleService.update(l2Id, ruleId, rule));
    }

    @DeleteMapping("/{ruleId}")
    public Result<Void> delete(@PathVariable Long l2Id, @PathVariable Long ruleId) {
        assessIndicatorL2RuleService.delete(l2Id, ruleId);
        return Result.ok();
    }
}
