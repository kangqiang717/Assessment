package com.assessment.dto;

import lombok.Data;

@Data
public class DbTypeVO {
    private String code;
    private String label;
    private int defaultPort;
    private String driverClass;
}
