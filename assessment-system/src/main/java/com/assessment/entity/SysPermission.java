package com.assessment.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_permission")
public class SysPermission extends BaseEntity {

    @TableId(type = IdType.AUTO)
    private Long id;
    private Long parentId;
    private String permCode;
    private String permName;
    /** DIR=目录 MENU=菜单 BUTTON=按钮 API=接口 */
    private String permType;
    private String path;
    private String icon;
    private Integer sortOrder;
    /** 1显示 0隐藏 */
    private Integer status;
}
