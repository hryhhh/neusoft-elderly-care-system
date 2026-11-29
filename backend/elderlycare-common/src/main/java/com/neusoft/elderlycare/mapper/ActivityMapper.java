package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.Activity;
import org.apache.ibatis.annotations.Param;

public interface ActivityMapper extends BaseMapper<Activity> {
    IPage<Activity> selectActivityPage(Page<Activity> page, @Param("keyword") String keyword);
}
