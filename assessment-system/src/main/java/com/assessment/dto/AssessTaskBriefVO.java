package com.assessment.dto;

import lombok.Data;

import java.time.LocalDate;

@Data
public class AssessTaskBriefVO {

    private Long id;
    private String taskCode;
    private Long periodId;
    private String periodName;
    private String evalType;
    private Long subjectId;
    private String subjectName;
    private String taskStatus;
    private LocalDate dueDate;
    private Boolean hasFill;
}
