package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.CareLevelChange;
import com.neusoft.elderlycare.mapper.CareLevelChangeMapper;
import org.springframework.stereotype.Service;

@Service
public class CareLevelChangeServiceImpl extends ServiceImpl<CareLevelChangeMapper, CareLevelChange> {

    public IPage<CareLevelChange> pageWithElder(PageQuery query) {
        Page<CareLevelChange> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectCareLevelChangePage(page, query.getKeyword());
    }
}
