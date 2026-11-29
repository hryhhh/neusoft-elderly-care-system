package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.CareSummary;
import com.neusoft.elderlycare.mapper.CareSummaryMapper;
import org.springframework.stereotype.Service;

@Service
public class CareSummaryServiceImpl extends ServiceImpl<CareSummaryMapper, CareSummary> {

    public IPage<CareSummary> pageWithElder(PageQuery query) {
        Page<CareSummary> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectCareSummaryPage(page, query.getKeyword());
    }
}
