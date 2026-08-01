package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.*;
import com.assessment.service.AssessFillManageService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/fills")
public class AssessFillController {

    private final AssessFillManageService assessFillManageService;

    public AssessFillController(AssessFillManageService assessFillManageService) {
        this.assessFillManageService = assessFillManageService;
    }

    @GetMapping
    public Result<Page<AssessFillVO>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String evalType,
            @RequestParam(defaultValue = "fill") String mode,
            @RequestParam(required = false) Long periodId,
            @RequestParam(required = false) String fillStatus,
            @RequestParam(required = false) String listTab,
            @RequestParam(required = false) String taskName,
            @RequestParam(required = false) String taskCode,
            @RequestParam(required = false) String periodType,
            @RequestParam(required = false) String assessCategory) {
        return Result.ok(assessFillManageService.page(page, size, evalType, mode, periodId, fillStatus, listTab,
                taskName, taskCode, periodType, assessCategory));
    }

    @GetMapping("/pending-tasks")
    public Result<List<AssessTaskBriefVO>> pendingTasks(
            @RequestParam(required = false) String evalType,
            @RequestParam(required = false) Long periodId) {
        return Result.ok(assessFillManageService.listPendingTasks(evalType, periodId));
    }

    @GetMapping("/{id}")
    public Result<AssessFillVO> get(@PathVariable Long id) {
        return Result.ok(assessFillManageService.getVo(id));
    }

    @PostMapping("/from-task/{taskId}")
    public Result<AssessFillVO> createFromTask(@PathVariable Long taskId) {
        return Result.ok(assessFillManageService.createFromTask(taskId));
    }

    @PutMapping("/{id}")
    public Result<AssessFillVO> save(@PathVariable Long id,
                                       @RequestBody AssessFillSaveRequest request,
                                       @RequestParam(defaultValue = "false") boolean audit) {
        return Result.ok(assessFillManageService.save(id, request, audit));
    }

    @PostMapping("/{fillId}/details/{detailId}/attachments")
    public Result<AssessFillAttachmentDTO> uploadAttachment(@PathVariable Long fillId,
                                                            @PathVariable Long detailId,
                                                            @RequestParam("file") org.springframework.web.multipart.MultipartFile file)
            throws Exception {
        return Result.ok(assessFillManageService.uploadDetailAttachment(fillId, detailId, file));
    }

    @DeleteMapping("/{fillId}/attachments/{attachmentId}")
    public Result<Void> deleteAttachment(@PathVariable Long fillId, @PathVariable Long attachmentId) {
        assessFillManageService.deleteDetailAttachment(fillId, attachmentId);
        return Result.ok();
    }

    @PostMapping("/{id}/submit")
    public Result<AssessFillVO> submit(@PathVariable Long id) {
        return Result.ok(assessFillManageService.submit(id));
    }

    @PostMapping("/{id}/audit")
    public Result<AssessFillVO> audit(@PathVariable Long id, @RequestBody AssessAuditRequest request) {
        return Result.ok(assessFillManageService.audit(id, request));
    }
}
