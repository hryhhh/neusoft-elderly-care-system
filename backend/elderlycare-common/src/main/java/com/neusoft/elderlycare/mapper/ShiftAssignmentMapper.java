package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.ShiftAssignment;
import org.apache.ibatis.annotations.Param;

public interface ShiftAssignmentMapper extends BaseMapper<ShiftAssignment> {
    IPage<ShiftAssignment> selectShiftAssignmentPage(Page<ShiftAssignment> page, @Param("keyword") String keyword);
}
