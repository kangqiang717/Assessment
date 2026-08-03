package com.assessment.dto;

import lombok.Data;

@Data
public class ScopeOptionVO {

    private Long id;
    private Long parentId;
    private String code;
    private String name;
    private String extra;
    private Boolean selected;
}
