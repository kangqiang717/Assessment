package com.assessment.service;

import com.assessment.dto.DashboardStatsVO;
import com.assessment.entity.DashboardStatsCache;
import com.assessment.mapper.DashboardStatsCacheMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Service;

@Service
public class DashboardStatsCacheService {

    private final DashboardStatsCacheMapper dashboardStatsCacheMapper;
    private final DashboardStatsComputeService dashboardStatsComputeService;
    private final ObjectMapper objectMapper;

    public DashboardStatsCacheService(DashboardStatsCacheMapper dashboardStatsCacheMapper,
                                      DashboardStatsComputeService dashboardStatsComputeService,
                                      ObjectMapper objectMapper) {
        this.dashboardStatsCacheMapper = dashboardStatsCacheMapper;
        this.dashboardStatsComputeService = dashboardStatsComputeService;
        this.objectMapper = objectMapper;
    }

    public DashboardStatsVO getCached(String roleType) {
        DashboardStatsCache row = dashboardStatsCacheMapper.selectOne(
                new LambdaQueryWrapper<DashboardStatsCache>().eq(DashboardStatsCache::getRoleType, roleType));
        if (row == null || row.getStatsJson() == null) {
            return null;
        }
        try {
            return objectMapper.readValue(row.getStatsJson(), DashboardStatsVO.class);
        } catch (Exception e) {
            return null;
        }
    }

    public String refreshAll() throws Exception {
        saveRoleStats("PLATFORM", dashboardStatsComputeService.computePlatformStats());
        saveRoleStats("DEPT", dashboardStatsComputeService.computeDeptStats());
        return "已刷新平台/部门首页统计缓存";
    }

    private void saveRoleStats(String roleType, DashboardStatsVO vo) throws Exception {
        vo.setRoleType(roleType);
        String json = objectMapper.writeValueAsString(vo);
        DashboardStatsCache existing = dashboardStatsCacheMapper.selectOne(
                new LambdaQueryWrapper<DashboardStatsCache>().eq(DashboardStatsCache::getRoleType, roleType));
        if (existing == null) {
            DashboardStatsCache row = new DashboardStatsCache();
            row.setRoleType(roleType);
            row.setStatsJson(json);
            dashboardStatsCacheMapper.insert(row);
        } else {
            existing.setStatsJson(json);
            dashboardStatsCacheMapper.updateById(existing);
        }
    }
}
