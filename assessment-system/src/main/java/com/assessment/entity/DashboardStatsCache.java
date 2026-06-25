package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("dashboard_stats_cache")
public class DashboardStatsCache {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String roleType;
    private String statsJson;
    private LocalDateTime updatedAt;
}
