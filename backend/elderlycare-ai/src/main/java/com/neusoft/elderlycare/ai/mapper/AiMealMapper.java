package com.neusoft.elderlycare.ai.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.neusoft.elderlycare.entity.Meal;
import org.apache.ibatis.annotations.Mapper;

/** AI 模块只读膳食表（A-04 关怀摘要饮食输入） */
@Mapper
public interface AiMealMapper extends BaseMapper<Meal> {
}
