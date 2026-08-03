package com.assessment.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    private final DemoRoleInterceptor demoRoleInterceptor;

    public WebMvcConfig(DemoRoleInterceptor demoRoleInterceptor) {
        this.demoRoleInterceptor = demoRoleInterceptor;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(demoRoleInterceptor).addPathPatterns("/api/**");
    }
}
