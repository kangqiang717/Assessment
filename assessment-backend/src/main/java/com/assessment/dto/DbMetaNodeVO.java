package com.assessment.dto;

import lombok.Data;

@Data
public class DbMetaNodeVO {
    private String nodeType;
    private String name;
    private String label;
    private String catalog;
    private String schema;
    private String tableType;
    private String dataType;
    private Integer columnSize;
    private Boolean nullable;
    private String remarks;
}
