package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.entity.AssessNotice;
import com.assessment.mapper.AssessNoticeMapper;
import com.assessment.service.AssessNoticeService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/notices")
public class AssessNoticeController {

    private final AssessNoticeMapper assessNoticeMapper;
    private final AssessNoticeService assessNoticeService;

    public AssessNoticeController(AssessNoticeMapper assessNoticeMapper,
                                  AssessNoticeService assessNoticeService) {
        this.assessNoticeMapper = assessNoticeMapper;
        this.assessNoticeService = assessNoticeService;
    }

    @GetMapping("/published")
    public Result<Page<AssessNotice>> listPublished(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String title,
            @RequestParam(required = false) String keyword) {
        LambdaQueryWrapper<AssessNotice> qw = new LambdaQueryWrapper<AssessNotice>()
                .eq(AssessNotice::getSendStatus, "SENT")
                .orderByDesc(AssessNotice::getSentAt)
                .orderByDesc(AssessNotice::getCreatedAt);
        String titleKw = StringUtils.hasText(title) ? title : keyword;
        if (StringUtils.hasText(titleKw)) {
            qw.like(AssessNotice::getTitle, titleKw);
        }
        return Result.ok(assessNoticeMapper.selectPage(new Page<>(page, size), qw));
    }

    @GetMapping
    public Result<Page<AssessNotice>> list(
            @RequestParam(defaultValue = "1") long page,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String noticeType,
            @RequestParam(required = false) String sendStatus,
            @RequestParam(required = false) String title,
            @RequestParam(required = false) String keyword) {
        LambdaQueryWrapper<AssessNotice> qw = new LambdaQueryWrapper<AssessNotice>()
                .orderByDesc(AssessNotice::getCreatedAt);
        if (StringUtils.hasText(noticeType)) {
            qw.eq(AssessNotice::getNoticeType, noticeType);
        }
        if (StringUtils.hasText(sendStatus)) {
            qw.eq(AssessNotice::getSendStatus, sendStatus);
        }
        String titleKw = StringUtils.hasText(title) ? title : keyword;
        if (StringUtils.hasText(titleKw)) {
            qw.like(AssessNotice::getTitle, titleKw);
        }
        return Result.ok(assessNoticeMapper.selectPage(new Page<AssessNotice>(page, size), qw));
    }

    @GetMapping("/{id:\\d+}")
    public Result<AssessNotice> get(@PathVariable Long id) {
        return Result.ok(assessNoticeService.getById(id));
    }

    @PostMapping
    public Result<AssessNotice> create(@RequestBody AssessNotice notice) {
        return Result.ok(assessNoticeService.create(notice));
    }

    @PutMapping("/{id:\\d+}")
    public Result<AssessNotice> update(@PathVariable Long id, @RequestBody AssessNotice notice) {
        return Result.ok(assessNoticeService.update(id, notice));
    }

    @DeleteMapping("/{id:\\d+}")
    public Result<Void> delete(@PathVariable Long id) {
        assessNoticeService.delete(id);
        return Result.ok();
    }

    @PostMapping("/{id:\\d+}/publish")
    public Result<AssessNotice> publish(@PathVariable Long id) {
        return Result.ok(assessNoticeService.publish(id));
    }

    @PostMapping("/{id:\\d+}/send")
    public Result<AssessNotice> send(@PathVariable Long id) {
        return Result.ok(assessNoticeService.publish(id));
    }
}
