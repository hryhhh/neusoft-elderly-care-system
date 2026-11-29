package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.Incident;
import org.apache.ibatis.annotations.Param;

import java.util.Map;

public interface IncidentMapper extends BaseMapper<Incident> {
    IPage<Incident> selectIncidentPage(Page<Incident> page, @Param("keyword") String keyword);

    /** P0-5：事件老人的姓名与所属护理单元（用于按等级圈定通知接收人） */
    Map<String, Object> selectElderUnitAndName(@Param("elderId") Long elderId);
}
