package com.neusoft.elderlycare.ai.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.neusoft.elderlycare.entity.NursingRecord;
import org.apache.ibatis.annotations.Mapper;

/** AI 模块只读护理记录表（A-02 记录质检 / A-04 关怀摘要输入） */
@Mapper
public interface AiNursingRecordMapper extends BaseMapper<NursingRecord> {
}
