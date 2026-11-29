package com.neusoft.elderlycare.ai;

import com.neusoft.elderlycare.service.RbacService;
import com.neusoft.elderlycare.service.impl.AiFeedbackServiceImpl;
import com.neusoft.elderlycare.service.impl.AiResultLogServiceImpl;
import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
import com.neusoft.elderlycare.service.impl.SysLockServiceImpl;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Import;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * P0-1：不再排除 SecurityAutoConfiguration 与 common 的 Security 配置，
 * AI 服务与其它业务服务一致走 JwtAuthenticationFilter/SecurityConfig：
 * 未携带有效 JWT 的 /ai/** 请求返回 401；A-01/A-05 另按数据范围过滤（见 AiAccessGuard）。
 */
@SpringBootApplication
@EnableDiscoveryClient
@EnableScheduling
@MapperScan({"com.neusoft.elderlycare.mapper", "com.neusoft.elderlycare.ai.mapper"})
@Import({ AiResultLogServiceImpl.class, AiFeedbackServiceImpl.class, SysLockServiceImpl.class, RbacService.class,
        AuditLogServiceImpl.class })
@ComponentScan(basePackages = { "com.neusoft.elderlycare.ai",
        "com.neusoft.elderlycare.config",
        "com.neusoft.elderlycare.security",
        "com.neusoft.elderlycare.mq" })
public class AiApplication {
    public static void main(String[] args) {
        SpringApplication.run(AiApplication.class, args);
    }
}
