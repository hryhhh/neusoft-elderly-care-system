package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.Medication;
import org.apache.ibatis.annotations.Param;

public interface MedicationMapper extends BaseMapper<Medication> {
    IPage<Medication> selectMedicationPage(Page<Medication> page, @Param("keyword") String keyword);
}
