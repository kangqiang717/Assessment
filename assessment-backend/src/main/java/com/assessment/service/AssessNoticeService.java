package com.assessment.service;

import com.assessment.common.BusinessException;
import com.assessment.entity.AssessNotice;
import com.assessment.mapper.AssessNoticeMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Service
public class AssessNoticeService {

    private final AssessNoticeMapper assessNoticeMapper;

    public AssessNoticeService(AssessNoticeMapper assessNoticeMapper) {
        this.assessNoticeMapper = assessNoticeMapper;
    }

    public AssessNotice getById(Long id) {
        AssessNotice notice = assessNoticeMapper.selectById(id);
        if (notice == null) {
            throw new BusinessException("通知不存在");
        }
        return notice;
    }

    public AssessNotice create(AssessNotice notice) {
        validate(notice, true);
        if (!StringUtils.hasText(notice.getNoticeCode())) {
            notice.setNoticeCode(generateNoticeCode());
        } else {
            checkCodeUnique(notice.getNoticeCode(), null);
        }
        fillDefaults(notice);
        assessNoticeMapper.insert(notice);
        return notice;
    }

    public AssessNotice update(Long id, AssessNotice notice) {
        AssessNotice existing = getById(id);
        if ("SENT".equals(existing.getSendStatus())) {
            throw new BusinessException("已发布的通知不可编辑");
        }
        validate(notice, false);
        if (StringUtils.hasText(notice.getNoticeCode())) {
            checkCodeUnique(notice.getNoticeCode(), id);
        }
        notice.setId(id);
        notice.setSendStatus(existing.getSendStatus());
        assessNoticeMapper.updateById(notice);
        return assessNoticeMapper.selectById(id);
    }

    public void delete(Long id) {
        getById(id);
        assessNoticeMapper.deleteById(id);
    }

    public AssessNotice publish(Long id) {
        AssessNotice notice = getById(id);
        if ("SENT".equals(notice.getSendStatus())) {
            throw new BusinessException("通知已发布，请勿重复操作");
        }
        notice.setSendStatus("SENT");
        notice.setSentAt(LocalDateTime.now());
        assessNoticeMapper.updateById(notice);
        return notice;
    }

    /** @deprecated 使用 {@link #publish(Long)} */
    public AssessNotice send(Long id) {
        return publish(id);
    }

    private void validate(AssessNotice notice, boolean isCreate) {
        if (!StringUtils.hasText(notice.getTitle())) {
            throw new BusinessException("标题不能为空");
        }
        if (!StringUtils.hasText(notice.getContent())) {
            throw new BusinessException("内容不能为空");
        }
        if (!StringUtils.hasText(notice.getNoticeType())) {
            throw new BusinessException("通知类型不能为空");
        }
    }

    private void fillDefaults(AssessNotice notice) {
        if (!StringUtils.hasText(notice.getTargetType())) {
            notice.setTargetType("ALL");
        }
        if (!StringUtils.hasText(notice.getSendStatus())) {
            notice.setSendStatus("DRAFT");
        }
    }

    private String generateNoticeCode() {
        String time = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));
        return "NT" + time;
    }

    private void checkCodeUnique(String code, Long excludeId) {
        LambdaQueryWrapper<AssessNotice> qw = new LambdaQueryWrapper<AssessNotice>()
                .eq(AssessNotice::getNoticeCode, code);
        if (excludeId != null) {
            qw.ne(AssessNotice::getId, excludeId);
        }
        if (assessNoticeMapper.selectCount(qw) > 0) {
            throw new BusinessException("通知编码已存在: " + code);
        }
    }
}
