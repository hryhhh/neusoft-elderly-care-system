package com.neusoft.elderlycare.feign;

import com.neusoft.elderlycare.common.ApiResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Map;

/**
 * 费用服务 Feign 客户端（退住结清联动 F2-05 / 仪表盘欠费口径 F7-04）
 */
@FeignClient(name = "elderlycare-service", path = "/fee-bills", contextId = "feeBill")
public interface FeeFeignClient {

    @GetMapping("/unpaid/summary")
    ApiResponse<Map<String, Object>> unpaidSummary(@RequestParam("elderId") Long elderId);

    @GetMapping("/arrears")
    ApiResponse<Map<String, Object>> arrears();
}
