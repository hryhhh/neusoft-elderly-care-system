package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.CarePlan;
import org.apache.ibatis.annotations.Param;

public interface CarePlanMapper extends BaseMapper<CarePlan> {
    IPage<CarePlan> selectCarePlanPage(Page<CarePlan> page, @Param("keyword") String keyword);
}
