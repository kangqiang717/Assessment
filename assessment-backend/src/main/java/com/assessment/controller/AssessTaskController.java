package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AssessPeriodAttachmentDTO;
import com.assessment.dto.AssessTaskSaveRequest;
import com.assessment.dto.AssessTaskVO;
import com.assessment.dto.BatchIdsRequest;
import com.assessment.dto.IndicatorTreeNode;
import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.dto.PeriodScopeConfigVO;
import com.assessment.dto.PeriodScopeSaveRequest;
import com.assessment.service.AssessPeriodScopeService;
import com.assessment.service.AssessTaskDispatchService;
import com.assessment.service.AssessTaskManageService;
import com.assessment.service.IndicatorTreeService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import java.util.List;

@RestController
@RequestMapping("/api/tasks")
public class AssessTaskController {

    private final AssessTaskManageService assessTaskManageService;
    private final AssessTaskDispatchService assessTaskDispatchService;
    private final IndicatorTreeService indicatorTreeService;
    private final AssessPeriodMapper assessPeriodMapper;
    private final AssessPeriodScopeService assessPeriodScopeService;

    public AssessTaskController(AssessTaskManageService assessTaskManageService,
                                AssessTaskDispatchService assessTaskDispatchService,
                                IndicatorTreeService indicatorTreeService,
                                AssessPeriodMapper assessPeriodMapper,
                                AssessPeriodScopeService assessPeriodScopeService) {
        this.assessTaskManageService = assessTaskManageService;
        this.assessTaskDispatchService = assessTaskDispatchService;
        this.indicatorTreeService = indicatorTreeService;
        this.assessPeriodMapper = assessPeriodMapper;
        this.assessPeriodScopeService = assessPeriodScopeService;
    }

    @GetMapping("/{id}/scope")
    public Result<PeriodScopeConfigVO> getScope(@PathVariable Long id) {
        return Result.ok(assessPeriodScopeService.getConfig(id));
    }

    @PutMapping("/{id}/scope")
    public Result<Void> saveScope(@PathVariable Long id, @RequestBody PeriodScopeSaveRequest request) {
        assessPeriodScopeService.saveConfig(id, request);
        return Result.ok();
    }

    @GetMapping("/period-templates")
    public Result<List<AssessPeriod>> periodTemplates() {
        return Result.ok(assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getStatus, "ACTIVE")
                        .and(w -> w.eq(AssessPeriod::getIsTemplate, 1)
                                .or().isNull(AssessPeriod::getContentMode))
                        .orderByDesc(AssessPeriod::getCreatedAt)
                        .orderByDesc(AssessPeriod::getId)));
    }

    @GetMapping("/indicator-tree")
    public Result<List<IndicatorTreeNode>> indicatorTree() {
        return Result.ok(indicatorTreeService.tree());
    }

    @GetMapping
    public Result<Page<AssessTaskVO>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String taskName,
            @RequestParam(required = false) String assessCategory) {
        return Result.ok(assessTaskManageService.page(page, size, taskName, assessCategory));
    }

    @GetMapping("/{id}")
    public Result<AssessTaskVO> get(@PathVariable Long id) {
        return Result.ok(assessTaskManageService.getVo(id));
    }

    @PostMapping
    public Result<AssessTaskVO> create(@RequestBody AssessTaskSaveRequest request) {
        return Result.ok(assessTaskManageService.create(request));
    }

    @PutMapping("/{id}")
    public Result<AssessTaskVO> update(@PathVariable Long id, @RequestBody AssessTaskSaveRequest request) {
        return Result.ok(assessTaskManageService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        assessTaskManageService.delete(id);
        return Result.ok();
    }

    @GetMapping("/export")
    public void export(HttpServletResponse response,
                       @RequestParam(required = false) String taskName) throws Exception {
        assessTaskManageService.exportExcel(response, taskName);
    }

    /** 平台管理员：向各考核主体下发 assess_task 填报任务 */
    @PostMapping("/{periodId}/dispatch")
    public Result<Integer> dispatch(@PathVariable Long periodId) {
        return Result.ok(assessTaskDispatchService.dispatch(periodId));
    }

    @PostMapping("/{id}/pause")
    public Result<Void> pause(@PathVariable Long id) {
        assessTaskManageService.pause(id);
        return Result.ok();
    }

    @PostMapping("/{id}/start")
    public Result<Void> start(@PathVariable Long id) {
        assessTaskManageService.start(id);
        return Result.ok();
    }

    @PostMapping("/{id}/resume")
    public Result<Void> resume(@PathVariable Long id) {
        assessTaskManageService.start(id);
        return Result.ok();
    }

    @PostMapping("/batch/start")
    public Result<Void> batchStart(@RequestBody BatchIdsRequest request) {
        assessTaskManageService.batchStart(request.getIds());
        return Result.ok();
    }

    @PostMapping("/batch/pause")
    public Result<Void> batchPause(@RequestBody BatchIdsRequest request) {
        assessTaskManageService.batchPause(request.getIds());
        return Result.ok();
    }

    @PostMapping("/batch/delete")
    public Result<Void> batchDelete(@RequestBody BatchIdsRequest request) {
        assessTaskManageService.batchDelete(request.getIds());
        return Result.ok();
    }

    @PostMapping("/{id}/attachments")
    public Result<AssessPeriodAttachmentDTO> uploadAttachment(@PathVariable Long id,
                                                              @RequestParam("file") MultipartFile file) throws Exception {
        return Result.ok(assessTaskManageService.uploadAttachment(id, file));
    }

    @DeleteMapping("/{id}/attachments/{attId}")
    public Result<Void> deleteAttachment(@PathVariable Long id, @PathVariable Long attId) {
        assessTaskManageService.deleteAttachment(id, attId);
        return Result.ok();
    }
}
