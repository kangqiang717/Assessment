package com.assessment.util;

import com.assessment.mapper.AssessPeriodMapper;
import com.assessment.mapper.AssessTaskMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.assessment.entity.AssessPeriod;
import com.assessment.entity.AssessTask;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 考核任务编码：KH + YYYYMMDD + 两位顺序号 + 周期/一次性后缀，如 KH2026061701D0617。
 */
public final class AssessCodeUtil {

    private AssessCodeUtil() {
    }

    public static String generateAssessTaskCode(String periodType, LocalDate date, LocalDateTime dateTime,
                                               AssessPeriodMapper periodMapper, AssessTaskMapper taskMapper) {
        LocalDate baseDate = date != null ? date : LocalDate.now();
        LocalDateTime baseDateTime = dateTime != null ? dateTime : LocalDateTime.now();
        String datePart = baseDate.format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        String seq = nextDailySequence(datePart, periodMapper);
        String suffix = buildPeriodSuffix(periodType, baseDate, baseDateTime, periodMapper, taskMapper);
        return "KH" + datePart + seq + suffix;
    }

    private static String nextDailySequence(String datePart, AssessPeriodMapper periodMapper) {
        if (periodMapper == null) {
            return "01";
        }
        String prefix = "KH" + datePart;
        long count = periodMapper.selectCount(new LambdaQueryWrapper<AssessPeriod>()
                .likeRight(AssessPeriod::getPeriodCode, prefix)
                .eq(AssessPeriod::getIsTemplate, 0));
        return String.format("%02d", count + 1);
    }

    /** 下发任务时使用的周期标识，与考核任务编码后缀规则一致。 */
    public static String cycleKey(String periodType, LocalDateTime dateTime, Long periodId,
                                  AssessTaskMapper taskMapper) {
        if (!StringUtils.hasText(periodType)) {
            return "";
        }
        LocalDateTime dt = dateTime != null ? dateTime : LocalDateTime.now();
        LocalDate date = dt.toLocalDate();
        if ("ONE_TIME".equals(periodType) && periodId != null && taskMapper != null) {
            long count = taskMapper.selectCount(new LambdaQueryWrapper<AssessTask>()
                    .eq(AssessTask::getPeriodId, periodId));
            return "OT" + String.format("%02d", count + 1);
        }
        return buildPeriodSuffix(periodType, date, dt, null, taskMapper);
    }

    private static String buildPeriodSuffix(String periodType, LocalDate date, LocalDateTime dateTime,
                                            AssessPeriodMapper periodMapper, AssessTaskMapper taskMapper) {
        if (!StringUtils.hasText(periodType)) {
            return "";
        }
        String mmdd = date.format(DateTimeFormatter.ofPattern("MMdd"));
        switch (periodType) {
            case "HOUR":
                return "HR" + dateTime.getHour();
            case "DAY":
                return "D" + mmdd;
            case "WEEK":
                return "WK" + mmdd;
            case "HALF_MONTH":
                return "HWK" + mmdd;
            case "MONTH":
                return "M" + String.format("%02d", date.getMonthValue());
            case "QUARTER": {
                int q = (date.getMonthValue() - 1) / 3 + 1;
                return "S" + q;
            }
            case "HALF_YEAR": {
                int month = date.getMonthValue() <= 6 ? 1 : 7;
                return "HY" + date.getYear() + String.format("%02d", month);
            }
            case "YEAR":
                return "Y" + date.getYear();
            case "ONE_TIME":
                return nextOneTimeSuffix(periodMapper);
            default:
                return "D" + mmdd;
        }
    }

    /** 去掉周期后缀，得到 KH+日期+序号 基础段，用于按周期重新拼接任务编码。 */
    public static String stripPeriodSuffix(String periodCode, String periodType) {
        if (!StringUtils.hasText(periodCode) || !StringUtils.hasText(periodType)) {
            return periodCode;
        }
        switch (periodType) {
            case "HOUR":
                return periodCode.replaceFirst("HR\\d+$", "");
            case "DAY":
                return periodCode.replaceFirst("D\\d{4}$", "");
            case "WEEK":
                return periodCode.replaceFirst("WK\\d{4}$", "");
            case "HALF_MONTH":
                return periodCode.replaceFirst("HWK\\d{4}$", "");
            case "MONTH":
                return periodCode.replaceFirst("M\\d{2}$", "");
            case "QUARTER":
                return periodCode.replaceFirst("S\\d$", "");
            case "HALF_YEAR":
                return periodCode.replaceFirst("HY\\d{6}$", "");
            case "YEAR":
                return periodCode.replaceFirst("Y\\d{4}$", "");
            case "ONE_TIME":
                return periodCode.replaceFirst("OT\\d{2}$", "");
            default:
                return periodCode;
        }
    }

    public static boolean usesDynamicCycleTaskCode(String periodType) {
        return StringUtils.hasText(periodType)
                && !"ONE_TIME".equals(periodType);
    }

    private static String nextOneTimeSuffix(AssessPeriodMapper periodMapper) {
        if (periodMapper == null) {
            return "OT01";
        }
        long count = periodMapper.selectCount(new LambdaQueryWrapper<AssessPeriod>()
                .eq(AssessPeriod::getPeriodType, "ONE_TIME")
                .eq(AssessPeriod::getIsTemplate, 0));
        return "OT" + String.format("%02d", count + 1);
    }
}
