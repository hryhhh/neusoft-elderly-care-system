package com.neusoft.elderlycare.ai.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.neusoft.elderlycare.entity.Customer;
import org.apache.ibatis.annotations.Mapper;

/** AI 模块只读客户表（运营问答/评估输入） */
@Mapper
public interface AiCustomerMapper extends BaseMapper<Customer> {
}
