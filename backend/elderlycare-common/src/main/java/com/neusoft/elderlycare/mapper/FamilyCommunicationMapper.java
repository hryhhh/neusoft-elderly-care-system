package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FamilyCommunication;
import org.apache.ibatis.annotations.Param;

public interface FamilyCommunicationMapper extends BaseMapper<FamilyCommunication> {
    IPage<FamilyCommunication> selectFamilyCommunicationPage(Page<FamilyCommunication> page, @Param("keyword") String keyword);
}
