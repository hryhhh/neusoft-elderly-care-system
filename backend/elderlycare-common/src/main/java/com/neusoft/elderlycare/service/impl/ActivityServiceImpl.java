package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Activity;
import com.neusoft.elderlycare.mapper.ActivityMapper;
import org.springframework.stereotype.Service;

@Service
public class ActivityServiceImpl extends ServiceImpl<ActivityMapper, Activity> {

    public IPage<Activity> pageWithOrganizer(PageQuery query) {
        Page<Activity> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectActivityPage(page, query.getKeyword());
    }
}
