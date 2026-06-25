package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_announcement")
public class AssessAnnouncement extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String announceCode;
    private String title;
    private String content;
    private Long periodId;
    private String scopeType;
    private String scopeIds;
    private String publishStatus;
    private LocalDateTime publishedAt;
    private LocalDateTime offlineAt;
    private Long createdBy;
}
