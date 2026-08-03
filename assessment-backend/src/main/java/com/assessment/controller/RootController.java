package com.assessment.controller;

import com.assessment.common.Result;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
public class RootController {

    @GetMapping("/")
    public Result<Map<String, String>> root() {
        Map<String, String> data = new HashMap<String, String>();
        data.put("application", "assessment-system");
        data.put("message", "考核评估系统 API 服务；请访问独立前端项目 assessment-frontend");
        data.put("health", "/api/health");
        data.put("swagger", "/swagger-ui.html");
        return Result.ok(data);
    }
}
