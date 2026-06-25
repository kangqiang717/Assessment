package com.assessment.dto;

import lombok.Data;

@Data
public class SqlPreviewRequest {
    private Long datasourceId;
    private String dbCatalog;
    private String dbSchema;
    private String sql;
    /** 预览最大行数，默认 50 */
    private Integer maxRows;
}
