package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FamilyVisit;
import org.apache.ibatis.annotations.Param;

public interface FamilyVisitMapper extends BaseMapper<FamilyVisit> {
    IPage<FamilyVisit> selectFamilyVisitPage(Page<FamilyVisit> page, @Param("keyword") String keyword);
}
