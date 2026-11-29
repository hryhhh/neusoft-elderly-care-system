package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.entity.Incident;
import com.neusoft.elderlycare.entity.SysNotification;
import com.neusoft.elderlycare.mapper.IncidentMapper;
import com.neusoft.elderlycare.mapper.SysNotificationMapper;
import com.neusoft.elderlycare.mapper.SysUserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 站内通知服务（P0-5）。
 *
 * PRD F7-03「按等级通知护理主管和院长」：
 * - 较重        → 事件老人所在护理单元的 R_NURSE_MANAGER（无单元归属时全体主管兜底）
 * - 严重 / 重大  → 追加通知 R_SUPERVISOR、R_ADMIN（院长）
 * - 一般        → 不产生站内通知（仅事件列表流转）
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class NotificationServiceImpl extends ServiceImpl<SysNotificationMapper, SysNotification> {

    public static final String BIZ_INCIDENT = "incident";

    private final SysUserMapper sysUserMapper;
    private final IncidentMapper incidentMapper;

    /**
     * 异常事件按等级推送站内通知，返回通知条数。
     */
    public int notifyIncident(Incident incident) {
        String level = incident.getLevel();
        if (level == null || level.isBlank() || incident.getId() == null) {
            return 0;
        }
        boolean mid = "较重".equals(level);
        boolean severe = "严重".equals(level) || "重大".equals(level);
        if (!mid && !severe) {
            return 0;
        }

        // 老人姓名与所属护理单元（决定主管圈定范围）
        String elderName = null;
        Long unitId = null;
        if (incident.getElderId() != null) {
            try {
                Map<String, Object> elder = incidentMapper.selectElderUnitAndName(incident.getElderId());
                if (elder != null) {
                    elderName = elder.get("name") == null ? null : String.valueOf(elder.get("name"));
                    unitId = toLong(elder.get("unitId"));
                }
            } catch (Exception e) {
                log.warn("[Notify] 查询事件老人信息失败: elderId={}, error={}", incident.getElderId(), e.getMessage());
            }
        }

        Map<Long, String> receivers = new LinkedHashMap<>();
        // ① 较重及以上 → 本单元护理主管
        List<Map<String, Object>> managers = sysUserMapper.selectUsersByRoleCode("R_NURSE_MANAGER");
        boolean unitMatched = false;
        for (Map<String, Object> m : managers) {
            Long mUnit = toLong(m.get("unitId"));
            if (unitId != null && unitId.equals(mUnit)) {
                receivers.putIfAbsent(toLong(m.get("id")), str(m.get("name")));
                unitMatched = true;
            }
        }
        if (!unitMatched) {
            // 事件未关联单元或单元内无主管：全体护理主管兜底
            for (Map<String, Object> m : managers) {
                receivers.putIfAbsent(toLong(m.get("id")), str(m.get("name")));
            }
        }
        // ② 严重/重大 → 追加院长与管理员
        if (severe) {
            for (String role : new String[]{"R_SUPERVISOR", "R_ADMIN"}) {
                for (Map<String, Object> m : sysUserMapper.selectUsersByRoleCode(role)) {
                    receivers.putIfAbsent(toLong(m.get("id")), str(m.get("name")));
                }
            }
        }
        if (receivers.isEmpty()) {
            log.warn("[Notify] 事件 {} 等级 {} 未找到任何接收人", incident.getId(), level);
            return 0;
        }

        String who = elderName == null ? "" : elderName;
        String title = String.format("【%s】异常事件-%s%s", level,
                incident.getIncidentType() == null ? "其他" : incident.getIncidentType(),
                who.isBlank() ? "" : "（" + who + "）");
        StringBuilder content = new StringBuilder();
        content.append("事件等级：").append(level);
        if (who.isBlank()) {
            content.append("，老人：#").append(incident.getElderId());
        }
        if (incident.getHappenTime() != null) {
            content.append("，发生时间：").append(incident.getHappenTime());
        }
        if (incident.getDescription() != null && !incident.getDescription().isBlank()) {
            String desc = incident.getDescription();
            content.append("，经过：").append(desc.length() > 100 ? desc.substring(0, 100) + "…" : desc);
        }
        content.append("。请及时处置。");

        int count = 0;
        for (Map.Entry<Long, String> entry : receivers.entrySet()) {
            SysNotification n = new SysNotification();
            n.setReceiverId(entry.getKey());
            n.setTitle(title);
            n.setContent(content.toString());
            n.setBizType(BIZ_INCIDENT);
            n.setBizId(incident.getId());
            n.setLevel(level);
            n.setReadFlag(0);
            save(n);
            count++;
        }
        log.info("[Notify] 事件 {} 等级 {} 已通知 {} 人: {}",
                incident.getId(), level, count, receivers.keySet());
        return count;
    }

    private Long toLong(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof Long l) {
            return l;
        }
        if (value instanceof Number num) {
            return num.longValue();
        }
        try {
            return Long.valueOf(value.toString());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String str(Object value) {
        return value == null ? null : String.valueOf(value);
    }
}
