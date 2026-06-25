package com.assessment.dto;

import lombok.Data;

@Data
public class AssessPeriodAttachmentDTO {

    private Long id;
    private String fileName;
    private String filePath;
    private Long fileSize;
    private String fileType;
}
