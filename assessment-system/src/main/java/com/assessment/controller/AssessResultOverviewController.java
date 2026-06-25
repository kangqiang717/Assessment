package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AssessResultOverviewVO;
import com.assessment.dto.BatchIdsRequest;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.SysUser;
import com.assessment.service.AssessResultOverviewService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/assessment-results")
public class AssessResultOverviewController {

    private final AssessResultOverviewService assessResultOverviewService;

    public AssessResultOverviewController(AssessResultOverviewService assessResultOverviewService) {
        this.assessResultOverviewService = assessResultOverviewService;
    }

    @GetMapping("/list")
    public Result<List<AssessResultOverviewVO>> list(@RequestParam(required = false) String taskName,
                                                     @RequestParam(required = false) String assessCategory,
                                                     @RequestParam(required = false) String fillStatus,
                                                     @RequestParam(required = false) String assessPhase,
                                                     @RequestParam(required = false) Long userId,
                                                     @RequestParam(required = false) String periodType,
                                                     @RequestParam(required = false) String sortField,
                                                     @RequestParam(required = false) String sortOrder) {
        return Result.ok(assessResultOverviewService.list(taskName, assessCategory, fillStatus, assessPhase,
                userId, periodType, sortField, sortOrder));
    }

    @GetMapping("/by-task")
    public Result<List<AssessResultOverviewVO>> byTask(@RequestParam(required = false) Long periodId,
                                                       @RequestParam(required = false) String fillStatus,
                                                       @RequestParam(required = false) String assessPhase) {
        if (periodId == null) {
            return Result.ok(assessResultOverviewService.listAll(fillStatus, assessPhase));
        }
        return Result.ok(assessResultOverviewService.listByTask(periodId, fillStatus, assessPhase));
    }

    @GetMapping("/by-target")
    public Result<List<AssessResultOverviewVO>> byTarget(@RequestParam(required = false) Long userId,
                                                         @RequestParam(required = false) String taskName,
                                                         @RequestParam(required = false) String fillStatus,
                                                         @RequestParam(required = false) String assessPhase) {
        return Result.ok(assessResultOverviewService.listByTarget(userId, taskName, fillStatus, assessPhase));
    }

    @GetMapping("/by-category")
    public Result<List<AssessResultOverviewVO>> byCategory(@RequestParam(required = false) String assessCategory,
                                                           @RequestParam(required = false) String fillStatus,
                                                           @RequestParam(required = false) String assessPhase) {
        return Result.ok(assessResultOverviewService.listByCategory(assessCategory, fillStatus, assessPhase));
    }

    @GetMapping("/task-options")
    public Result<List<AssessPeriod>> taskOptions() {
        return Result.ok(assessResultOverviewService.listTaskOptions());
    }

    @GetMapping("/target-options")
    public Result<List<SysUser>> targetOptions() {
        return Result.ok(assessResultOverviewService.listTargetUserOptions());
    }
}
