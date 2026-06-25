package com.assessment.service;

import com.assessment.entity.AssessFill;
import com.assessment.entity.AssessPeriod;
import com.assessment.mapper.AssessFillMapper;
import com.assessment.mapper.AssessPeriodMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
public class OverdueFillCheckService {

    private static final DateTimeFormatter CODE_FMT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final AssessFillMapper assessFillMapper;
    private final AssessPeriodMapper assessPeriodMapper;

    public OverdueFillCheckService(AssessFillMapper assessFillMapper,
                                   AssessPeriodMapper assessPeriodMapper) {
        this.assessFillMapper = assessFillMapper;
        this.assessPeriodMapper = assessPeriodMapper;
    }

    public String checkOverdueFills() {
        LocalDate today = LocalDate.now();
        int marked = 0;
        List<AssessPeriod> overduePeriods = assessPeriodMapper.selectList(
                new LambdaQueryWrapper<AssessPeriod>()
                        .eq(AssessPeriod::getIsTemplate, 0)
                        .lt(AssessPeriod::getEndDate, today)
                        .ne(AssessPeriod::getStatus, "CLOSED"));
        for (AssessPeriod period : overduePeriods) {
            period.setStatus("CLOSED");
            assessPeriodMapper.updateById(period);
            long draftCount = assessFillMapper.selectCount(new LambdaQueryWrapper<AssessFill>()
                    .eq(AssessFill::getPeriodId, period.getId())
                    .in(AssessFill::getFillStatus, "DRAFT", "REJECTED"));
            if (draftCount == 0) {
                AssessFill fill = new AssessFill();
                fill.setFillCode("FILL" + LocalDateTime.now().format(CODE_FMT));
                fill.setPeriodId(period.getId());
                fill.setFillStatus("DRAFT");
                fill.setRemark("超时未填报（系统自动生成）");
                assessFillMapper.insert(fill);
                marked++;
            }
        }
        return "已检查超时考核 " + overduePeriods.size() + " 个，补建待填报记录 " + marked + " 条";
    }
}
