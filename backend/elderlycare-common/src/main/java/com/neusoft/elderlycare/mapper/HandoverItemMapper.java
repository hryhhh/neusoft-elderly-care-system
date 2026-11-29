package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.HandoverItem;
import org.apache.ibatis.annotations.Param;

public interface HandoverItemMapper extends BaseMapper<HandoverItem> {
    IPage<HandoverItem> selectHandoverItemPage(Page<HandoverItem> page, @Param("keyword") String keyword);
}
