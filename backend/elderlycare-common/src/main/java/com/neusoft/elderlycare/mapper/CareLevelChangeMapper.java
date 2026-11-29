package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.CareLevelChange;
import org.apache.ibatis.annotations.Param;

public interface CareLevelChangeMapper extends BaseMapper<CareLevelChange> {
    IPage<CareLevelChange> selectCareLevelChangePage(Page<CareLevelChange> page, @Param("keyword") String keyword);
}
