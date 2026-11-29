package com.neusoft.elderlycare.dashboard;

import com.neusoft.elderlycare.config.FeignAuthInterceptor;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;

@SpringBootApplication
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.neusoft.elderlycare.feign")
// 排除通用令牌透传拦截器，由 DashboardFeignInterceptor 重签为全量口径令牌
@ComponentScan(basePackages = "com.neusoft.elderlycare", excludeFilters =
        @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = FeignAuthInterceptor.class))
@MapperScan({"com.neusoft.elderlycare.dashboard.mapper", "com.neusoft.elderlycare.mapper"})
public class DashboardApplication {
    public static void main(String[] args) {
        SpringApplication.run(DashboardApplication.class, args);
    }
}
