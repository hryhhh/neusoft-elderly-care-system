package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.InspectionPlan;
import com.neusoft.elderlycare.mapper.InspectionPlanMapper;
import org.springframework.stereotype.Service;

@Service
public class InspectionPlanServiceImpl extends ServiceImpl<InspectionPlanMapper, InspectionPlan> {

    public IPage<InspectionPlan> pageWithChecker(PageQuery query) {
        Page<InspectionPlan> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectInspectionPlanPage(page, query.getKeyword());
    }
}
