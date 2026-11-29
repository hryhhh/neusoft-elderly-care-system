package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.AbilityAssessment;
import org.apache.ibatis.annotations.Param;

public interface AbilityAssessmentMapper extends BaseMapper<AbilityAssessment> {
    IPage<AbilityAssessment> selectAbilityAssessmentPage(Page<AbilityAssessment> page, @Param("keyword") String keyword);
}
