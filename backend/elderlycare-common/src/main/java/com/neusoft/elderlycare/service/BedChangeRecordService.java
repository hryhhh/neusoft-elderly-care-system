package com.neusoft.elderlycare.service;

import com.neusoft.elderlycare.entity.BedChangeRecord;
import com.neusoft.elderlycare.mapper.BedChangeRecordMapper;
import com.neusoft.elderlycare.security.DataScopeContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class BedChangeRecordService {

    public static final String TYPE_CHECK_IN = "入住占用";
    public static final String TYPE_TRANSFER = "调床";
    public static final String TYPE_CHECK_OUT = "退住释放";
    public static final String TYPE_REFERRAL = "转介";

    private final BedChangeRecordMapper bedChangeRecordMapper;

    public void recordCheckIn(Long bedId, Long elderId, String reason) {
        record(bedId, elderId, TYPE_CHECK_IN, null, bedId, reason, currentOperator());
    }

    public void recordCheckOut(Long bedId, Long elderId, String reason) {
        record(bedId, elderId, TYPE_CHECK_OUT, bedId, null, reason, currentOperator());
    }

    public void recordTransfer(Long fromBedId, Long toBedId, Long elderId, String reason) {
        record(toBedId, elderId, TYPE_TRANSFER, fromBedId, toBedId, reason, currentOperator());
    }

    public void record(Long bedId, Long elderId, String changeType, Long fromBedId, Long toBedId,
            String reason, Long operatorId) {
        BedChangeRecord record = new BedChangeRecord();
        record.setBedId(bedId);
        record.setElderId(elderId);
        record.setChangeType(changeType);
        record.setFromBedId(fromBedId);
        record.setToBedId(toBedId);
        record.setReason(reason);
        record.setOperatorId(operatorId);
        try {
            bedChangeRecordMapper.insert(record);
            log.info("[BedChange] 床位变更留痕: type={}, bedId={}, elderId={}, from={}, to={}",
                    changeType, bedId, elderId, fromBedId, toBedId);
        } catch (Exception e) {
            log.error("[BedChange] 床位变更留痕失败: type={}, bedId={}, elderId={}, error={}",
                    changeType, bedId, elderId, e.getMessage());
        }
    }

    private Long currentOperator() {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return scope == null ? null : scope.userId();
    }
}