package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.CarePlanItem;
import com.neusoft.elderlycare.mapper.CarePlanItemMapper;
import org.springframework.stereotype.Service;

@Service
public class CarePlanItemServiceImpl extends ServiceImpl<CarePlanItemMapper, CarePlanItem> {

    public IPage<CarePlanItem> pageWithNames(PageQuery query) {
        Page<CarePlanItem> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectCarePlanItemPage(page, query.getKeyword());
    }
}
