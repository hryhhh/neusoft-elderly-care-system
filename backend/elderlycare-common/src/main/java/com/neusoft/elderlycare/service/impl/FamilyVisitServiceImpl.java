package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FamilyVisit;
import com.neusoft.elderlycare.mapper.FamilyVisitMapper;
import org.springframework.stereotype.Service;

@Service
public class FamilyVisitServiceImpl extends ServiceImpl<FamilyVisitMapper, FamilyVisit> {

    public IPage<FamilyVisit> pageWithElder(PageQuery query) {
        Page<FamilyVisit> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectFamilyVisitPage(page, query.getKeyword());
    }
}
