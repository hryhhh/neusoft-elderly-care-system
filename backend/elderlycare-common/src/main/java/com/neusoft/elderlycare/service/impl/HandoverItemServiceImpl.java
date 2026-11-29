package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.HandoverItem;
import com.neusoft.elderlycare.mapper.HandoverItemMapper;
import org.springframework.stereotype.Service;

@Service
public class HandoverItemServiceImpl extends ServiceImpl<HandoverItemMapper, HandoverItem> {

    public IPage<HandoverItem> pageWithElder(PageQuery query) {
        Page<HandoverItem> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectHandoverItemPage(page, query.getKeyword());
    }
}
