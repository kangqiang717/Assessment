package com.assessment.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class AssessFillSaveRequest {

    private String remark;
    private String fillerName;
    private String fillerPhone;
    private List<DetailItem> details;

    @Data
    public static class DetailItem {
        private Long id;
        private Long indicatorId;
        private BigDecimal fillValue;
        private BigDecimal score;
        private String manualRemark;
    }
}
