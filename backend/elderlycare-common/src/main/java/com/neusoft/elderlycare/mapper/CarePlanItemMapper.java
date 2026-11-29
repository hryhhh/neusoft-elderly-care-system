package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.CarePlanItem;
import org.apache.ibatis.annotations.Param;

public interface CarePlanItemMapper extends BaseMapper<CarePlanItem> {
    IPage<CarePlanItem> selectCarePlanItemPage(Page<CarePlanItem> page, @Param("keyword") String keyword);
}
