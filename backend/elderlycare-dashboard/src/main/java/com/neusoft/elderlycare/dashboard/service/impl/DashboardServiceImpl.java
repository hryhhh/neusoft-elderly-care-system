package com.neusoft.elderlycare.dashboard.service.impl;

import com.neusoft.elderlycare.entity.CheckIn;
import com.neusoft.elderlycare.entity.NursingRecord;
import com.neusoft.elderlycare.feign.*;
import com.neusoft.elderlycare.dashboard.service.DashboardService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class DashboardServiceImpl implements DashboardService {
    private final CustomerFeignClient customerFeignClient;
    private final BedFeignClient bedFeignClient;
    private final NursingFeignClient nursingFeignClient;
    private final ServicePurchaseFeignClient servicePurchaseFeignClient;
    private final CheckInFeignClient checkInFeignClient;
    private final FeeFeignClient feeFeignClient;
    private final IncidentFeignClient incidentFeignClient;

    @Override
    public Map<String, Object> stats() {
        Map<String, Object> data = new LinkedHashMap<>();

        // 通过 Feign 调用各服务获取统计数据
        long totalCustomers = Optional.ofNullable(customerFeignClient.count(null).getData()).orElse(0L);
        long checkedIn = Optional.ofNullable(customerFeignClient.count(1).getData()).orElse(0L);
        long freeBeds = 0L;
        long totalBeds = 0L;
        Map<String, Long> bedStats = bedFeignClient.statusStats().getData();
        if (bedStats != null) {
            freeBeds = bedStats.getOrDefault("空闲", 0L);
            totalBeds = bedStats.values().stream().mapToLong(Long::longValue).sum();
        }
        List<NursingRecord> records = Optional.ofNullable(nursingFeignClient.listAll().getData())
                .orElse(Collections.emptyList());
        long nursingRecords = records.size();
        long servicePurchases = Optional.ofNullable(servicePurchaseFeignClient.count().getData()).orElse(0L);

        data.put("totalCustomers", totalCustomers);
        data.put("checkedInCustomers", checkedIn);
        data.put("freeBeds", freeBeds);
        data.put("nursingRecords", nursingRecords);
        data.put("servicePurchases", servicePurchases);
        data.put("bedStats", bedStats != null ? bedStats : Map.of());
        data.put("checkInTrend", checkInTrend());
        data.put("nursingStats", nursingStats());
        data.put("opsIndicators", opsIndicators(totalBeds, checkedIn, records));
        return data;
    }

    /**
     * 运营指标（F7-04）：入住率 / 护理完成率 / 欠费 / 未结案事件数。
     * 各指标独立降级，单一依赖不可用不影响整体看板。
     */
    private Map<String, Object> opsIndicators(long totalBeds, long checkedIn, List<NursingRecord> records) {
        Map<String, Object> ops = new LinkedHashMap<>();

        double occupancyRate = totalBeds == 0 ? 0.0 : Math.round(checkedIn * 10000.0 / totalBeds) / 100.0;
        ops.put("occupancyRate", occupancyRate);
        ops.put("occupancyCaliber", "在住老人数 / 床位总数（含维修与预留床位）");

        long finished = records.stream()
                .filter(r -> "已完成".equals(r.getResult()))
                .count();
        double completionRate = records.isEmpty() ? 0.0 : Math.round(finished * 10000.0 / records.size()) / 100.0;
        ops.put("careCompletionRate", completionRate);
        ops.put("careCompletionCaliber", "护理记录中结果=已完成的占比（全量口径）");

        try {
            Map<String, Object> arrears = feeFeignClient.arrears().getData();
            ops.put("unpaidBillCount", arrears == null ? 0 : arrears.getOrDefault("unpaidBillCount", 0));
            ops.put("unpaidAmount", arrears == null ? 0 : arrears.getOrDefault("unpaidAmount", 0));
            ops.put("arrearsCaliber", "状态=待支付/部分支付且未缴金额>0 的账单汇总");
        } catch (Exception e) {
            log.warn("[Dashboard] 欠费指标暂不可用: {}", e.getMessage());
            ops.put("unpaidBillCount", 0);
            ops.put("unpaidAmount", 0);
        }

        try {
            Long openIncidents = Optional.ofNullable(incidentFeignClient.openCount().getData()).orElse(0L);
            ops.put("openIncidents", openIncidents);
            ops.put("incidentCaliber", "状态=待处置/处置中的异常事件数");
        } catch (Exception e) {
            log.warn("[Dashboard] 事件指标暂不可用: {}", e.getMessage());
            ops.put("openIncidents", 0);
        }
        return ops;
    }

    private List<Map<String, Object>> checkInTrend() {
        List<Map<String, Object>> rows = new ArrayList<>();
        LocalDate today = LocalDate.now();
        List<CheckIn> allCheckIns = Optional.ofNullable(checkInFeignClient.listAll().getData())
                .orElse(Collections.emptyList());

        for (int i = 6; i >= 0; i--) {
            LocalDate day = today.minusDays(i);
            long count = allCheckIns.stream()
                    .filter(ci -> day.equals(ci.getCheckInDate()))
                    .count();
            rows.add(Map.of("date", day.toString(), "count", count));
        }
        return rows;
    }

    private List<Map<String, Object>> nursingStats() {
        List<NursingRecord> records = Optional.ofNullable(nursingFeignClient.listAll().getData())
                .orElse(Collections.emptyList());
        Map<String, Long> grouped = new LinkedHashMap<>();
        for (NursingRecord record : records) {
            grouped.merge(record.getResult() == null ? "未填写" : record.getResult(), 1L, Long::sum);
        }
        return grouped.entrySet().stream()
                .map(entry -> Map.<String, Object>of("name", entry.getKey(), "value", entry.getValue()))
                .toList();
    }
}
