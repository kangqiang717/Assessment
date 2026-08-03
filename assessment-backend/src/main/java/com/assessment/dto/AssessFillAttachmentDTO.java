package com.assessment.dto;

import lombok.Data;

@Data
public class AssessFillAttachmentDTO {

    private Long id;
    private Long fillId;
    private Long fillDetailId;
    private String fileName;
    private String fileUrl;
    private Long fileSize;
}
