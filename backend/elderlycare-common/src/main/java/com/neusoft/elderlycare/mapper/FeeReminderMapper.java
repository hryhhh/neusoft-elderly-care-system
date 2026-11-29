package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FeeReminder;
import org.apache.ibatis.annotations.Param;

public interface FeeReminderMapper extends BaseMapper<FeeReminder> {
    IPage<FeeReminder> selectFeeReminderPage(Page<FeeReminder> page, @Param("keyword") String keyword);
}
