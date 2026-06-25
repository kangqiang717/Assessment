package com.assessment.dto;

import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
public class SqlPreviewResult {
    private List<String> columns;
    private List<Map<String, Object>> rows;
    private int rowCount;
    private boolean truncated;
    private Long elapsedMs;
}
