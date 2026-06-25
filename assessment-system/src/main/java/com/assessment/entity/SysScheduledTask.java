package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_scheduled_task")
public class SysScheduledTask extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String taskCode;
    private String taskName;
    private String taskDesc;
    /** 每日执行时间 HH:mm */
    private String executeTime;
    /** 1启用 0停止 */
    private Integer status;
    private LocalDateTime lastRunAt;
    private String lastRunStatus;
    private String lastRunMessage;
    private Long lastDurationMs;
    private Integer sortOrder;
}
