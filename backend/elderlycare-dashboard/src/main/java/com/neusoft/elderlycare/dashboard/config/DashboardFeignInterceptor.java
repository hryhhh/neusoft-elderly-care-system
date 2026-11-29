package com.neusoft.elderlycare.dashboard.config;

import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.security.JwtTokenProvider;
import feign.RequestInterceptor;
import feign.RequestTemplate;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * 仪表盘 Feign 拦截器 — 聚合看板按全量口径统计（F7-04 口径说明即全量）。
 *
 * 将调用者的令牌重签为 dataScope=ORG 的同用户令牌：手机号、角色声明不变，
 * 下游经 UserDetailsServiceImpl 从库中加载的权限（@PreAuthorize）不受影响，
 * 仅数据范围放大，避免护理员（SELF）/未绑定单元角色（UNIT）调用的
 * 老人、床位、入住、欠费等聚合指标被过滤为空。
 *
 * 取代通用 FeignAuthInterceptor（已在 DashboardApplication 中排除）。
 */
@Component
@RequiredArgsConstructor
public class DashboardFeignInterceptor implements RequestInterceptor {

    private final JwtTokenProvider tokenProvider;

    @Override
    public void apply(RequestTemplate template) {
        ServletRequestAttributes attributes =
                (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
        if (attributes == null) {
            return;
        }
        String authorization = attributes.getRequest().getHeader("Authorization");
        if (authorization == null || authorization.isBlank()) {
            return;
        }
        // 兜底：透传原始令牌（令牌缺失或解析失败时保持既有行为）
        template.header("Authorization", authorization);
        String token = authorization.startsWith("Bearer ") ? authorization.substring(7) : authorization;
        try {
            if (!tokenProvider.validate(token)) {
                return;
            }
            String orgToken = tokenProvider.generateToken(
                    tokenProvider.getPhone(token),
                    tokenProvider.getRole(token),
                    tokenProvider.getUserId(token),
                    tokenProvider.getRoleCodes(token),
                    DataScopeContext.ORG,
                    tokenProvider.getUnitId(token));
            template.header("Authorization", "Bearer " + orgToken);
        } catch (Exception ignored) {
            // 重签失败时沿用原始令牌
        }
    }
}
