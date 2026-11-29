package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.Handover;
import org.apache.ibatis.annotations.Param;

public interface HandoverMapper extends BaseMapper<Handover> {
    IPage<Handover> selectHandoverPage(Page<Handover> page, @Param("keyword") String keyword);
}
