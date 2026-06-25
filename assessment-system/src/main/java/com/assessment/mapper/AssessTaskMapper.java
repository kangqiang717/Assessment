package com.assessment.mapper;

import com.assessment.entity.AssessTask;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AssessTaskMapper extends BaseMapper<AssessTask> {

    @Select("SELECT COUNT(*) FROM assess_task WHERE period_id = #{periodId} AND deleted = 0")
    long countByPeriodId(Long periodId);
}
