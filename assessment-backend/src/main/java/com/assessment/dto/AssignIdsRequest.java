package com.assessment.dto;

import lombok.Data;

import java.util.List;

@Data
public class AssignIdsRequest {

    private List<Long> ids;
}
