package com.neusoft.elderlycare.user.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.SysNotification;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.NotificationServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 我的站内通知（P0-5）。所有登录用户可查看/签收自己的通知。
 */
@RestController
@RequestMapping("/notifications")
@RequiredArgsConstructor
@Tag(name = "站内通知", description = "我的通知列表、未读数、标记已读（P0-5 异常事件按等级通知）")
public class SysNotificationController {

    private final NotificationServiceImpl notificationService;

    private Long currentUserId() {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return scope == null ? null : scope.userId();
    }

    @Operation(summary = "我的通知分页", description = "按接收人过滤,时间倒序")
    @GetMapping("/my")
    public ApiResponse<IPage<SysNotification>> my(PageQuery query) {
        Long uid = currentUserId();
        Page<SysNotification> page = new Page<>(query.getCurrent(), query.getSize());
        LambdaQueryWrapper<SysNotification> w = new LambdaQueryWrapper<SysNotification>()
                .eq(SysNotification::getReceiverId, uid)
                .orderByDesc(SysNotification::getId);
        return ApiResponse.success(notificationService.page(page, w));
    }

    @Operation(summary = "未读数", description = "当前用户未读通知数量（前端红点轮询）")
    @GetMapping("/unread-count")
    public ApiResponse<Long> unreadCount() {
        return ApiResponse.success(notificationService.lambdaQuery()
                .eq(SysNotification::getReceiverId, currentUserId())
                .eq(SysNotification::getReadFlag, 0)
                .count());
    }

    @Operation(summary = "标记已读", description = "仅可签收自己的通知")
    @PutMapping("/{id}/read")
    public ApiResponse<Void> markRead(@Parameter(description = "通知ID", required = true) @PathVariable Long id) {
        SysNotification n = notificationService.getById(id);
        if (n == null) {
            return new ApiResponse<>(404, "通知不存在", null);
        }
        Long uid = currentUserId();
        if (n.getReceiverId() == null || !n.getReceiverId().equals(uid)) {
            return new ApiResponse<>(403, "仅可签收本人的通知", null);
        }
        n.setReadFlag(1);
        notificationService.updateById(n);
        return ApiResponse.success();
    }

    @Operation(summary = "全部已读", description = "当前用户全部通知标记已读")
    @PutMapping("/read-all")
    public ApiResponse<Map<String, Object>> markAllRead() {
        java.util.List<SysNotification> unread = notificationService.lambdaQuery()
                .eq(SysNotification::getReceiverId, currentUserId())
                .eq(SysNotification::getReadFlag, 0)
                .list();
        for (SysNotification n : unread) {
            n.setReadFlag(1);
            notificationService.updateById(n);
        }
        return ApiResponse.success(Map.of("marked", unread.size()));
    }
}
