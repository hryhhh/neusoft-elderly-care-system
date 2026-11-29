package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Medication;
import com.neusoft.elderlycare.mapper.MedicationMapper;
import org.springframework.stereotype.Service;

@Service
public class MedicationServiceImpl extends ServiceImpl<MedicationMapper, Medication> {

    public IPage<Medication> pageWithElder(PageQuery query) {
        Page<Medication> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectMedicationPage(page, query.getKeyword());
    }
}
