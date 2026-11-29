package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FeeBill;
import com.neusoft.elderlycare.entity.FeeBillDetail;
import com.neusoft.elderlycare.entity.FeeItem;
import com.neusoft.elderlycare.entity.FeeRule;
import com.neusoft.elderlycare.mapper.FeeBillDetailMapper;
import com.neusoft.elderlycare.mapper.FeeBillMapper;
import com.neusoft.elderlycare.mapper.FeeItemMapper;
import com.neusoft.elderlycare.mapper.FeeRuleMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class FeeBillServiceImpl extends ServiceImpl<FeeBillMapper, FeeBill> {

    public static final String STATUS_DRAFT = "待生成";
    public static final String STATUS_PENDING_PUBLISH = "待发布";
    public static final String STATUS_PENDING_PAY = "待支付";
    public static final String STATUS_PARTIAL = "部分支付";
    public static final String STATUS_PAID = "已支付";
    public static final String STATUS_CLOSED = "已关闭";

    /** 护理费 fee_type：按老人 care_level 匹配「护理服务费(等级)」档位 */
    private static final String FEE_TYPE_NURSING = "护理费";

    private final FeeBillMapper feeBillMapper;
    private final FeeBillDetailMapper feeBillDetailMapper;
    private final FeeItemMapper feeItemMapper;
    private final FeeRuleMapper feeRuleMapper;

    /**
     * 月度账单幂等生成：按 (elder_id, bill_month) 唯一键保证重跑安全。
     *
     * P0-2 计费口径（PRD F6-02「按入住天数、照护等级和实际消费生成账单」）：
     * ① 入住天数折算——取老人当月有效入住区间（check_in × check_out，口径同 v_open_occupancy），
     *    月中入住/退住按天折算；整月入住的「月」档项目按全月计，非整月按 月单价/当月天数×实际天数 折算；
     * ② 照护等级——「护理费」类项目仅保留名称匹配老人 care_level 的档位（护理服务费(介护一级) 等）；
     * ③ 实际消费——生效中的 service_purchase × care_service 单价挂接为账单明细
     *    （按次服务须购买日期落在账期内，包月服务生效即按月计）。
     *
     * @return 账单；当月无有效入住天数时返回 null（不生成空账单）
     */
    @Transactional
    public FeeBill generateMonthlyBill(Long elderId, String billMonth) {
        FeeBill existing = getOne(new LambdaQueryWrapper<FeeBill>()
                .eq(FeeBill::getElderId, elderId)
                .eq(FeeBill::getBillMonth, billMonth), false);
        if (existing != null) {
            log.info("[FeeBill] 账单已存在，跳过生成: elderId={}, billMonth={}, billNo={}",
                    elderId, billMonth, existing.getBillNo());
            return existing;
        }

        YearMonth ym = YearMonth.parse(billMonth);
        LocalDate monthStart = ym.atDay(1);
        LocalDate monthEnd = ym.atEndOfMonth();
        int daysInMonth = ym.lengthOfMonth();

        // ① 当月有效占用天数（月中入住/退住按天折算）
        int billableDays = occupancyDays(elderId, monthStart, monthEnd, daysInMonth);
        if (billableDays <= 0) {
            log.info("[FeeBill] 老人当月无有效入住，跳过生成: elderId={}, billMonth={}", elderId, billMonth);
            return null;
        }
        boolean fullMonth = billableDays >= daysInMonth;

        // ② 计费规则：取账期内生效区间重叠的规则
        List<FeeRule> rules = effectiveRules(monthStart, monthEnd);
        String careLevel = feeBillMapper.selectCareLevel(elderId);

        FeeBill bill = new FeeBill();
        bill.setBillNo(
                "B" + billMonth.replace("-", "") + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        bill.setElderId(elderId);
        bill.setBillMonth(billMonth);
        bill.setTotalAmount(BigDecimal.ZERO);
        bill.setPaidAmount(BigDecimal.ZERO);
        bill.setUnpaidAmount(BigDecimal.ZERO);
        bill.setStatus(STATUS_DRAFT);
        feeBillMapper.insert(bill);

        BigDecimal total = BigDecimal.ZERO;
        List<String> skippedNursingNotes = new ArrayList<>();

        for (FeeRule rule : rules) {
            FeeItem item = feeItemMapper.selectById(rule.getFeeItemId());
            if (item == null || item.getEnabled() == null || item.getEnabled() != 1) {
                continue;
            }
            // 押金为入住一次性费用，不进月度账单
            if ("押金".equals(item.getFeeType())) {
                continue;
            }
            BigDecimal unitPrice = rule.getPrice() == null ? BigDecimal.ZERO : rule.getPrice();
            BigDecimal qty;
            BigDecimal amount;
            String sourceDesc;

            if (FEE_TYPE_NURSING.equals(item.getFeeType())) {
                // ② 照护等级匹配：护理费只取本档（如 护理服务费(介护一级)）
                if (careLevel == null || careLevel.isBlank() || !item.getItemName().contains(careLevel)) {
                    skippedNursingNotes.add(item.getItemName() + "(老人等级:" + careLevel + ")");
                    continue;
                }
            }

            switch (rule.getBillingMode() == null ? "月" : rule.getBillingMode()) {
                case "天" -> {
                    // 按天项目：单价 × 实际入住天数
                    qty = BigDecimal.valueOf(billableDays);
                    amount = unitPrice.multiply(qty);
                    sourceDesc = item.getItemName() + "（天×" + billableDays + "天）";
                }
                case "次" -> {
                    qty = BigDecimal.ONE;
                    amount = unitPrice;
                    sourceDesc = item.getItemName() + "（次）";
                }
                default -> {
                    // 月档项目：整月按全月；非整月按 单价/当月天数×实际天数 折算
                    if (fullMonth) {
                        qty = BigDecimal.ONE;
                        amount = unitPrice;
                        sourceDesc = item.getItemName() + "（月）";
                    } else {
                        qty = BigDecimal.valueOf(billableDays).divide(BigDecimal.valueOf(daysInMonth), 4,
                                RoundingMode.HALF_UP);
                        amount = unitPrice.multiply(qty).setScale(2, RoundingMode.HALF_UP);
                        sourceDesc = item.getItemName() + "（月，折算" + billableDays + "/" + daysInMonth + "天）";
                    }
                }
            }

            FeeBillDetail detail = new FeeBillDetail();
            detail.setBillId(bill.getId());
            detail.setFeeItemId(rule.getFeeItemId());
            detail.setQty(qty);
            detail.setUnitPrice(unitPrice);
            detail.setAmount(amount);
            detail.setSourceDesc(sourceDesc);
            feeBillDetailMapper.insert(detail);

            total = total.add(amount);
        }
        if (!skippedNursingNotes.isEmpty()) {
            log.info("[FeeBill] 护理费按等级过滤: elderId={}, careLevel={}, 跳过={}",
                    elderId, careLevel, skippedNursingNotes);
        }

        // ③ 实际消费挂接：生效中的服务购买
        total = total.add(appendConsumptionDetails(bill.getId(), elderId, monthStart, monthEnd));

        bill.setTotalAmount(total);
        bill.setUnpaidAmount(total);
        feeBillMapper.updateById(bill);
        log.info("[FeeBill] 账单生成成功: billNo={}, elderId={}, billMonth={}, days={}/{}, total={}",
                bill.getBillNo(), elderId, billMonth, billableDays, daysInMonth, total);
        return bill;
    }

    /**
     * 当月有效入住天数：check_in 区间与账期求交集后按自然天累加（闭区间）。
     * 退住日期口径与 v_open_occupancy 一致——取该次入住之后最早一次退住；无退住即视为在住至月末。
     */
    private int occupancyDays(Long elderId, LocalDate monthStart, LocalDate monthEnd, int daysInMonth) {
        List<Map<String, Object>> intervals = feeBillMapper.selectOccupancyIntervals(elderId, monthEnd);
        int days = 0;
        for (Map<String, Object> row : intervals) {
            LocalDate start = toLocalDate(row.get("startDate"));
            if (start == null) {
                continue;
            }
            LocalDate end = toLocalDate(row.get("endDate"));
            LocalDate from = start.isAfter(monthStart) ? start : monthStart;
            LocalDate to;
            if (end == null) {
                to = monthEnd; // 在住
            } else {
                to = end.isBefore(monthEnd) ? end : monthEnd;
            }
            if (to.isBefore(from)) {
                continue; // 本次入住已在账期开始前退住
            }
            long overlap = ChronoUnit.DAYS.between(from, to) + 1;
            days += (int) Math.min(overlap, daysInMonth);
        }
        return Math.min(days, daysInMonth);
    }

    /** 实际消费明细：按次服务须购买日期在账期内；包月服务生效即计。返回合计金额。 */
    private BigDecimal appendConsumptionDetails(Long billId, Long elderId, LocalDate monthStart, LocalDate monthEnd) {
        List<Map<String, Object>> purchases = feeBillMapper.selectMonthPurchases(elderId, monthStart, monthEnd);
        BigDecimal sum = BigDecimal.ZERO;
        for (Map<String, Object> row : purchases) {
            String serviceName = row.get("serviceName") == null ? "服务消费" : String.valueOf(row.get("serviceName"));
            BigDecimal price = toBigDecimal(row.get("price"));
            String period = row.get("period") == null ? "" : String.valueOf(row.get("period"));
            LocalDate firstDate = toLocalDate(row.get("firstDate"));

            if (period.contains("次") && (firstDate == null || firstDate.isBefore(monthStart))) {
                continue; // 按次服务：仅计账期内购买
            }
            FeeBillDetail detail = new FeeBillDetail();
            detail.setBillId(billId);
            detail.setQty(BigDecimal.ONE);
            detail.setUnitPrice(price == null ? BigDecimal.ZERO : price);
            detail.setAmount(price == null ? BigDecimal.ZERO : price);
            detail.setSourceDesc(serviceName + "（实际消费" + (firstDate == null ? "" : "，购买于" + firstDate) + "）");
            feeBillDetailMapper.insert(detail);
            sum = sum.add(detail.getAmount());
        }
        if (sum.signum() > 0) {
            log.info("[FeeBill] 实际消费挂接: elderId={}, items={}, amount={}", elderId, purchases.size(), sum);
        }
        return sum;
    }

    /** 账期内生效的计费规则（生效日≤月末 且 失效日≥月初或未失效）；无匹配时回退全部已生效规则 */
    private List<FeeRule> effectiveRules(LocalDate monthStart, LocalDate monthEnd) {
        List<FeeRule> rules = feeRuleMapper.selectList(new LambdaQueryWrapper<FeeRule>()
                .le(FeeRule::getEffectiveDate, monthEnd)
                .and(w -> w.isNull(FeeRule::getExpireDate).or().ge(FeeRule::getExpireDate, monthStart)));
        if (rules.isEmpty()) {
            rules = feeRuleMapper.selectList(new LambdaQueryWrapper<FeeRule>()
                    .le(FeeRule::getEffectiveDate, monthEnd));
        }
        return rules;
    }

    private LocalDate toLocalDate(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof LocalDate d) {
            return d;
        }
        if (value instanceof java.sql.Date d) {
            return d.toLocalDate();
        }
        if (value instanceof LocalDateTime dt) {
            return dt.toLocalDate();
        }
        if (value instanceof java.sql.Timestamp ts) {
            return ts.toLocalDateTime().toLocalDate();
        }
        try {
            return LocalDate.parse(String.valueOf(value).substring(0, 10));
        } catch (Exception e) {
            return null;
        }
    }

    private BigDecimal toBigDecimal(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof BigDecimal d) {
            return d;
        }
        try {
            return new BigDecimal(String.valueOf(value));
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public IPage<FeeBill> pageWithElder(PageQuery query) {
        Page<FeeBill> page = new Page<>(query.getCurrent(), query.getSize());
        return feeBillMapper.selectFeeBillPage(page, query.getKeyword());
    }

    /**
     * 批量补跑（P0-2 手工补跑接口底层）：对指定老人集合幂等生成某账期账单。
     *
     * @return 本次新生成的账单数（已存在的不重复计）
     */
    public Map<String, Object> generateBatch(List<Long> elderIds, String billMonth) {
        if (elderIds == null || elderIds.isEmpty()) {
            throw new BusinessException("未指定老人范围");
        }
        int created = 0;
        int skipped = 0;
        int noOccupancy = 0;
        int failed = 0;
        for (Long elderId : elderIds) {
            boolean exists = getOne(new LambdaQueryWrapper<FeeBill>()
                    .eq(FeeBill::getElderId, elderId)
                    .eq(FeeBill::getBillMonth, billMonth), false) != null;
            try {
                FeeBill bill = generateMonthlyBill(elderId, billMonth);
                if (bill == null) {
                    noOccupancy++;
                } else if (exists) {
                    skipped++;
                } else {
                    created++;
                }
            } catch (Exception e) {
                failed++;
                log.error("[FeeBill] 批量生成失败: elderId={}, billMonth={}, error={}", elderId, billMonth, e.getMessage());
            }
        }
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("billMonth", billMonth);
        result.put("total", elderIds.size());
        result.put("created", created);
        result.put("skippedExisting", skipped);
        result.put("noOccupancy", noOccupancy);
        result.put("failed", failed);
        return result;
    }

    @Transactional
    public FeeBill publish(Long billId, Long operatorId) {
        FeeBill bill = getById(billId);
        if (bill == null) {
            throw new BusinessException("账单不存在");
        }
        if (!STATUS_DRAFT.equals(bill.getStatus()) && !STATUS_PENDING_PUBLISH.equals(bill.getStatus())) {
            throw new BusinessException("仅待发布账单可发布");
        }
        bill.setStatus(STATUS_PENDING_PAY);
        bill.setPublishedAt(LocalDateTime.now());
        bill.setPublishBy(operatorId);
        updateById(bill);
        return bill;
    }

    /**
     * 欠费汇总（F7-04 仪表盘口径）：未结清账单数、欠费总额、涉及老人数。
     */
    public Map<String, Object> arrearsStats() {
        List<FeeBill> unpaid = list(new LambdaQueryWrapper<FeeBill>()
                .in(FeeBill::getStatus, STATUS_PENDING_PAY, STATUS_PARTIAL)
                .gt(FeeBill::getUnpaidAmount, BigDecimal.ZERO));
        BigDecimal total = unpaid.stream()
                .map(b -> b.getUnpaidAmount() == null ? BigDecimal.ZERO : b.getUnpaidAmount())
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        long elders = unpaid.stream().map(FeeBill::getElderId).distinct().count();
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("unpaidBillCount", unpaid.size());
        data.put("unpaidAmount", total);
        data.put("unpaidElders", elders);
        return data;
    }

    /**
     * 指定老人未结清账单摘要（F2-05 退住结清联动）。
     */
    public Map<String, Object> unpaidSummary(Long elderId) {
        List<FeeBill> unpaid = list(new LambdaQueryWrapper<FeeBill>()
                .eq(FeeBill::getElderId, elderId)
                .in(FeeBill::getStatus, STATUS_PENDING_PAY, STATUS_PARTIAL)
                .gt(FeeBill::getUnpaidAmount, BigDecimal.ZERO));
        BigDecimal total = unpaid.stream()
                .map(b -> b.getUnpaidAmount() == null ? BigDecimal.ZERO : b.getUnpaidAmount())
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("unpaidCount", unpaid.size());
        data.put("unpaidAmount", total);
        return data;
    }
}
