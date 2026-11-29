package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.Handover;
import com.neusoft.elderlycare.mapper.HandoverMapper;
import org.springframework.stereotype.Service;

@Service
public class HandoverServiceImpl extends ServiceImpl<HandoverMapper, Handover> {

    public IPage<Handover> pageWithStaff(PageQuery query) {
        Page<Handover> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectHandoverPage(page, query.getKeyword());
    }
}
