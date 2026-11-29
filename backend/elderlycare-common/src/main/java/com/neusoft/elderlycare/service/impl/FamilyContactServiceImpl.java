package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FamilyContact;
import com.neusoft.elderlycare.mapper.FamilyContactMapper;
import org.springframework.stereotype.Service;

@Service
public class FamilyContactServiceImpl extends ServiceImpl<FamilyContactMapper, FamilyContact> {

    public IPage<FamilyContact> pageWithElder(PageQuery query) {
        Page<FamilyContact> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectFamilyContactPage(page, query.getKeyword());
    }
}
