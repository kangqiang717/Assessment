package com.assessment.controller;

import com.assessment.common.Result;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.sql.Connection;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/health")
public class HealthController {

    private final DataSource dataSource;

    public HealthController(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @GetMapping
    public Result<Map<String, Object>> health() {
        Map<String, Object> data = new HashMap<String, Object>();
        data.put("status", "UP");
        data.put("application", "assessment-system");
        try (Connection conn = dataSource.getConnection()) {
            data.put("database", conn.getMetaData().getDatabaseProductName());
            data.put("dbConnected", true);
        } catch (Exception e) {
            data.put("dbConnected", false);
            data.put("dbError", e.getMessage());
        }
        return Result.ok(data);
    }
}
