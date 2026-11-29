package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FamilyContact;
import org.apache.ibatis.annotations.Param;

public interface FamilyContactMapper extends BaseMapper<FamilyContact> {
    IPage<FamilyContact> selectFamilyContactPage(Page<FamilyContact> page, @Param("keyword") String keyword);
}
