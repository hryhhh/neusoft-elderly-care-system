package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.CareSummary;
import org.apache.ibatis.annotations.Param;

public interface CareSummaryMapper extends BaseMapper<CareSummary> {
    IPage<CareSummary> selectCareSummaryPage(Page<CareSummary> page, @Param("keyword") String keyword);
}
