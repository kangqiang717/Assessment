package com.assessment.util;

import com.assessment.common.BusinessException;

import java.util.LinkedHashMap;
import java.util.Map;

public final class DictExcelUtil {

    private static final Map<String, String> ORG_TYPE_LABELS = new LinkedHashMap<>();
    private static final Map<String, String> ENABLE_STATUS_LABELS = new LinkedHashMap<>();

    static {
        ORG_TYPE_LABELS.put("GOV", "政府机关");
        ORG_TYPE_LABELS.put("DEPT", "部门");
        ORG_TYPE_LABELS.put("ENTERPRISE", "企事业单位");
        ORG_TYPE_LABELS.put("OTHER", "其他");
        ENABLE_STATUS_LABELS.put("1", "启用");
        ENABLE_STATUS_LABELS.put("0", "停用");
    }

    private DictExcelUtil() {
    }

    public static String orgTypeLabel(String code) {
        return ORG_TYPE_LABELS.getOrDefault(code, code);
    }

    public static String orgTypeCode(String labelOrCode) {
        return resolve(ORG_TYPE_LABELS, labelOrCode, "机构类型");
    }

    public static String enableStatusLabel(Integer status) {
        if (status == null) return "";
        return ENABLE_STATUS_LABELS.getOrDefault(String.valueOf(status), String.valueOf(status));
    }

    public static int enableStatusCode(String labelOrCode) {
        String code = resolve(ENABLE_STATUS_LABELS, labelOrCode, "状态");
        return Integer.parseInt(code);
    }

    private static String resolve(Map<String, String> codeToLabel, String labelOrCode, String fieldName) {
        if (labelOrCode == null || labelOrCode.trim().isEmpty()) {
            return null;
        }
        String v = labelOrCode.trim();
        if (codeToLabel.containsKey(v)) {
            return v;
        }
        for (Map.Entry<String, String> e : codeToLabel.entrySet()) {
            if (e.getValue().equals(v)) {
                return e.getKey();
            }
        }
        throw new BusinessException(fieldName + "无效: " + v);
    }
}
