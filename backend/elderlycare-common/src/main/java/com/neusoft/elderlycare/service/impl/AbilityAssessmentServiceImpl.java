package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.AbilityAssessment;
import com.neusoft.elderlycare.mapper.AbilityAssessmentMapper;
import org.springframework.stereotype.Service;

@Service
public class AbilityAssessmentServiceImpl extends ServiceImpl<AbilityAssessmentMapper, AbilityAssessment> {

    public IPage<AbilityAssessment> pageWithElder(PageQuery query) {
        Page<AbilityAssessment> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectAbilityAssessmentPage(page, query.getKeyword());
    }
}
