package com.assessment.mapper;

import com.assessment.entity.SysPermission;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface SysPermissionMapper extends BaseMapper<SysPermission> {

    @Select("SELECT COUNT(*) FROM sys_permission WHERE parent_id = #{parentId} AND deleted = 0")
    long countByParentId(Long parentId);

    @Select("SELECT COUNT(*) FROM sys_role_permission WHERE permission_id = #{permissionId}")
    long countRoleRef(Long permissionId);
}
