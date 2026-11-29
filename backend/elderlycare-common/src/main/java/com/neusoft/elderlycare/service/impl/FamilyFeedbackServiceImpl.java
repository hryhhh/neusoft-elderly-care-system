package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FamilyFeedback;
import com.neusoft.elderlycare.mapper.FamilyFeedbackMapper;
import org.springframework.stereotype.Service;

@Service
public class FamilyFeedbackServiceImpl extends ServiceImpl<FamilyFeedbackMapper, FamilyFeedback> {

    public IPage<FamilyFeedback> pageWithElder(PageQuery query) {
        Page<FamilyFeedback> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectFamilyFeedbackPage(page, query.getKeyword());
    }
}
