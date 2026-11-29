package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.Shift;
import org.apache.ibatis.annotations.Param;

public interface ShiftMapper extends BaseMapper<Shift> {
    IPage<Shift> selectShiftPage(Page<Shift> page, @Param("keyword") String keyword);
}
