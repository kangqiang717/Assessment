package com.assessment.util;

public final class IndicatorCodeUtil {

    private IndicatorCodeUtil() {
    }

    public static int compare(String left, String right) {
        if (left == null && right == null) {
            return 0;
        }
        if (left == null) {
            return -1;
        }
        if (right == null) {
            return 1;
        }
        String[] leftParts = left.split("\\.");
        String[] rightParts = right.split("\\.");
        int len = Math.max(leftParts.length, rightParts.length);
        for (int i = 0; i < len; i++) {
            int leftNum = i < leftParts.length ? parsePart(leftParts[i]) : 0;
            int rightNum = i < rightParts.length ? parsePart(rightParts[i]) : 0;
            if (leftNum != rightNum) {
                return Integer.compare(leftNum, rightNum);
            }
        }
        return left.compareTo(right);
    }

    private static int parsePart(String part) {
        try {
            return Integer.parseInt(part.trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
