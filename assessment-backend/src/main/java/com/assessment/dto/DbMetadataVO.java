package com.assessment.dto;

import lombok.Data;

import java.util.List;

@Data
public class DbMetadataVO {
    private String dbProduct;
    private String dbVersion;
    private List<DbMetaNodeVO> catalogs;
    private List<DbMetaNodeVO> schemas;
    private List<DbMetaNodeVO> tables;
    private List<DbMetaNodeVO> columns;
}
