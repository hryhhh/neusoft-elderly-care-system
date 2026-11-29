package com.neusoft.elderlycare.feign;

import com.neusoft.elderlycare.common.ApiResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * 异常事件 Feign 客户端（仪表盘事件数口径 F7-04）
 */
@FeignClient(name = "elderlycare-nursing", path = "/incidents", contextId = "incident")
public interface IncidentFeignClient {

    @GetMapping("/open-count")
    ApiResponse<Long> openCount();
}
