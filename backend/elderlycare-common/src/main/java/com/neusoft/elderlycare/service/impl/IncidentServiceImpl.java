package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Incident;
import com.neusoft.elderlycare.mapper.IncidentMapper;
import org.springframework.stereotype.Service;

@Service
public class IncidentServiceImpl extends ServiceImpl<IncidentMapper, Incident> {

    public IPage<Incident> pageWithElder(PageQuery query) {
        Page<Incident> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectIncidentPage(page, query.getKeyword());
    }
}
