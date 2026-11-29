package com.neusoft.elderlycare.bed.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BedStatus;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Bed;
import com.neusoft.elderlycare.bed.mapper.BedMapper;
import com.neusoft.elderlycare.bed.service.BedService;
import com.neusoft.elderlycare.service.BedChangeRecordService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class BedServiceImpl extends ServiceImpl<BedMapper, Bed> implements BedService {

    private final BedMapper bedMapper;
    private final BedChangeRecordService bedChangeRecordService;

    @Override
    public boolean save(Bed entity) {
        bedMapper.physicallyRemoveConflict(entity.getRoomNo(), entity.getBedNo());
        entity.setStatus(BedStatus.normalize(entity.getStatus()));
        if (entity.getCustomerId() != null) {
            entity.setStatus(BedStatus.OCCUPIED);
        } else if (entity.getStatus() == null) {
            entity.setStatus(BedStatus.FREE);
        }
        return super.save(entity);
    }

    @Override
    public boolean updateById(Bed entity) {
        entity.setStatus(BedStatus.normalize(entity.getStatus()));
        if (entity.getCustomerId() != null) {
            entity.setStatus(BedStatus.OCCUPIED);
        } else if (BedStatus.isOccupied(entity.getStatus())) {
            entity.setStatus(BedStatus.FREE);
        }
        return super.updateById(entity);
    }

    @Transactional
    public void assign(Long bedId, Long customerId) {
        Bed bed = getById(bedId);
        if (bed == null)
            throw new BusinessException("床位不存在");
        if (!BedStatus.isAvailable(bed.getStatus()))
            throw new BusinessException("床位当前不可分配");
        bed.setCustomerId(customerId);
        bed.setStatus(BedStatus.OCCUPIED);
        super.updateById(bed);
        bedChangeRecordService.recordCheckIn(bedId, customerId, "入住分配床位");
    }

    @Transactional
    public void release(Long bedId) {
        Bed bed = getById(bedId);
        if (bed == null)
            throw new BusinessException("床位不存在");
        Long previousCustomerId = bed.getCustomerId();
        bed.setCustomerId(null);
        bed.setStatus(BedStatus.FREE);
        super.updateById(bed);
        bedChangeRecordService.recordCheckOut(bedId, previousCustomerId, "退住释放床位");
    }

    @Override
    public IPage<Bed> pageWithCustomer(PageQuery query) {
        Page<Bed> page = new Page<>(query.getCurrent(), query.getSize());
        return bedMapper.selectBedPage(page, query.getKeyword());
    }

    @Override
    public Map<String, Long> statusStats() {
        Map<String, Long> stats = new LinkedHashMap<>();
        for (String status : BedStatus.ALL) {
            stats.put(status, count(new LambdaQueryWrapper<Bed>().eq(Bed::getStatus, status)));
        }
        return stats;
    }
}