package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.InspectionPlan;
import org.apache.ibatis.annotations.Param;

public interface InspectionPlanMapper extends BaseMapper<InspectionPlan> {
    IPage<InspectionPlan> selectInspectionPlanPage(Page<InspectionPlan> page, @Param("keyword") String keyword);
}
