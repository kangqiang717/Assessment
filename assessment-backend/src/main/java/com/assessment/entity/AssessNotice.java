package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_notice")
public class AssessNotice extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String noticeCode;
    private String title;
    private String content;
    private String noticeType;
    private String bizType;
    private Long bizId;
    private String targetType;
    private String targetIds;
    private String sendStatus;
    private LocalDateTime sentAt;
    private Long createdBy;
}
