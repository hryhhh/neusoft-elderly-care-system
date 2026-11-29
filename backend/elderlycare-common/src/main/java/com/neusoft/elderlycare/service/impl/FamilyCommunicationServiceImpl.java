package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FamilyCommunication;
import com.neusoft.elderlycare.mapper.FamilyCommunicationMapper;
import org.springframework.stereotype.Service;

@Service
public class FamilyCommunicationServiceImpl extends ServiceImpl<FamilyCommunicationMapper, FamilyCommunication> {

    public IPage<FamilyCommunication> pageWithElder(PageQuery query) {
        Page<FamilyCommunication> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectFamilyCommunicationPage(page, query.getKeyword());
    }
}
