package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.ActivityParticipation;
import com.neusoft.elderlycare.mapper.ActivityParticipationMapper;
import org.springframework.stereotype.Service;

@Service
public class ActivityParticipationServiceImpl extends ServiceImpl<ActivityParticipationMapper, ActivityParticipation> {

    public IPage<ActivityParticipation> pageWithElder(PageQuery query) {
        Page<ActivityParticipation> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectActivityParticipationPage(page, query.getKeyword());
    }

    /** 同一老人同一活动仅一条有效参与记录（uk_act_elder 兜底前的业务校验） */
    @Override
    public boolean save(ActivityParticipation entity) {
        if (entity.getActivityId() == null || entity.getElderId() == null) {
            throw new BusinessException("活动与老人均不能为空");
        }
        Long dup = lambdaQuery()
                .eq(ActivityParticipation::getActivityId, entity.getActivityId())
                .eq(ActivityParticipation::getElderId, entity.getElderId()).count();
        if (dup != null && dup > 0) {
            throw new BusinessException("该老人已在此活动登记过，请直接修改原记录");
        }
        return super.save(entity);
    }
}
