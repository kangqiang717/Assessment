package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_period")
public class AssessPeriod extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String periodCode;
    private String periodName;
    private String periodType;
    /** Quartz Cron 表达式（6位） */
    private String cronExpression;
    /** 周评价起始星期 1-7 */
    private Integer cycleStartWeekday;
    /** 起始日 1-31 */
    private Integer cycleStartDay;
    /** 起始月 1-12 */
    private Integer cycleStartMonth;
    /** 考核类型：REGION/DEPT/POST */
    private String assessCategory;
    private Long cycleTemplateId;
    private LocalDate startDate;
    private LocalDate endDate;
    private LocalDate auditStartDate;
    private Integer isTemplate;
    private String status;
    private String remark;
    private String contentMode;
    private java.math.BigDecimal totalScore;
    /** 是否允许填报时上传附件 */
    private Integer allowAttachment;
    private Long createdBy;
}
