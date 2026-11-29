package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.ActivityParticipation;
import org.apache.ibatis.annotations.Param;

public interface ActivityParticipationMapper extends BaseMapper<ActivityParticipation> {
    IPage<ActivityParticipation> selectActivityParticipationPage(Page<ActivityParticipation> page, @Param("keyword") String keyword);
}
