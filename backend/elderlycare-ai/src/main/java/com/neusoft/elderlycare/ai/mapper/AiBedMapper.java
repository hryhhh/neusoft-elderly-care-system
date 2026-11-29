package com.neusoft.elderlycare.ai.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.neusoft.elderlycare.entity.Bed;
import org.apache.ibatis.annotations.Mapper;

/** AI 模块只读床位表（运营问答指标） */
@Mapper
public interface AiBedMapper extends BaseMapper<Bed> {
}
