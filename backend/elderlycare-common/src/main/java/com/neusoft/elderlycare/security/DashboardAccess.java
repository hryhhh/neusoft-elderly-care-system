package com.neusoft.elderlycare.security;

/**
 * 仪表盘聚合端点（客户/床位统计、入住趋势、欠费汇总、未结案事件数）的访问规则。
 *
 * 与 DashboardController 的可见角色保持一致：仪表盘对全体员工角色开放后，
 * 这些聚合端点需同样放行，否则调用被拒（HTTP 200 + code 403，Feign 取到 data=null），
 * 看板指标会静默显示为 0。仅聚合统计，不暴露记录明细。
 */
public final class DashboardAccess {

    public static final String RULE =
            "hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE','SOCIAL_WORKER','FINANCE')"
                    + " or hasAnyAuthority('R_ADMIN','R_SUPERVISOR','R_NURSE_MANAGER','R_CAREGIVER','R_SOCIAL_WORKER','R_FINANCE')";

    private DashboardAccess() {
    }
}
