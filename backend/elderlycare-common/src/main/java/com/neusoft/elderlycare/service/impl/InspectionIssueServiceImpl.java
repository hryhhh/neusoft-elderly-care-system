package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.InspectionIssue;
import com.neusoft.elderlycare.mapper.InspectionIssueMapper;
import org.springframework.stereotype.Service;

@Service
public class InspectionIssueServiceImpl extends ServiceImpl<InspectionIssueMapper, InspectionIssue> {

    public IPage<InspectionIssue> pageWithOwner(PageQuery query) {
        Page<InspectionIssue> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectInspectionIssuePage(page, query.getKeyword());
    }
}
