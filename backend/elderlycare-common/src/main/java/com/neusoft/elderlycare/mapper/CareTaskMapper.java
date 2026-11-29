package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.CareTask;
import org.apache.ibatis.annotations.Param;

public interface CareTaskMapper extends BaseMapper<CareTask> {
    IPage<CareTask> selectCareTaskPage(Page<CareTask> page, @Param("keyword") String keyword);
}
