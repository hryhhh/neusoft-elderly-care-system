package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FamilyFeedback;
import org.apache.ibatis.annotations.Param;

public interface FamilyFeedbackMapper extends BaseMapper<FamilyFeedback> {
    IPage<FamilyFeedback> selectFamilyFeedbackPage(Page<FamilyFeedback> page, @Param("keyword") String keyword);
}
