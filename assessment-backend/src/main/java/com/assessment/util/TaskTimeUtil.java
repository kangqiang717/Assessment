package com.assessment.util;

import com.assessment.common.BusinessException;

import java.util.regex.Pattern;

public final class TaskTimeUtil {

    private static final Pattern TIME_PATTERN = Pattern.compile("^([01]?\\d|2[0-3]):[0-5]\\d$");

    private TaskTimeUtil() {
    }

    public static String normalizeTime(String executeTime) {
        String[] parts = executeTime.trim().split(":");
        int hour = Integer.parseInt(parts[0]);
        int minute = Integer.parseInt(parts[1]);
        return String.format("%02d:%02d", hour, minute);
    }

    public static void validateTime(String executeTime) {
        if (!TIME_PATTERN.matcher(normalizeTime(executeTime)).matches()) {
            throw new BusinessException("执行时间格式应为 HH:mm，例如 00:00");
        }
    }

    public static String toCron(String executeTime) {
        String[] parts = normalizeTime(executeTime).split(":");
        int hour = Integer.parseInt(parts[0]);
        int minute = Integer.parseInt(parts[1]);
        return String.format("0 %d %d * * ?", minute, hour);
    }
}
