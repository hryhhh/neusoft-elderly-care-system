package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.InspectionIssue;
import org.apache.ibatis.annotations.Param;

public interface InspectionIssueMapper extends BaseMapper<InspectionIssue> {
    IPage<InspectionIssue> selectInspectionIssuePage(Page<InspectionIssue> page, @Param("keyword") String keyword);
}
