package com.assessment.dto;

import lombok.Data;

import java.util.List;

@Data
public class BatchIdsRequest {
    private List<Long> ids;
}
