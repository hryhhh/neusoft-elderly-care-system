package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Shift;
import com.neusoft.elderlycare.mapper.ShiftMapper;
import org.springframework.stereotype.Service;

@Service
public class ShiftServiceImpl extends ServiceImpl<ShiftMapper, Shift> {

    public IPage<Shift> pageWithCount(PageQuery query) {
        Page<Shift> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectShiftPage(page, query.getKeyword());
    }
}
