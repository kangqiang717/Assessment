package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("assess_subject")
public class AssessSubject extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private String subjectCode;
    private String subjectName;
    private String subjectType;
    private Long parentId;
    private String levelType;
    private String contactUser;
    private String contactPhone;
    private Integer sortOrder;
    private Integer status;
    private String remark;
}
