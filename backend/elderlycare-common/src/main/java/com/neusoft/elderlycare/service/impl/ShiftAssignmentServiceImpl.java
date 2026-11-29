package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.ShiftAssignment;
import com.neusoft.elderlycare.mapper.ShiftAssignmentMapper;
import org.springframework.stereotype.Service;

@Service
public class ShiftAssignmentServiceImpl extends ServiceImpl<ShiftAssignmentMapper, ShiftAssignment> {

    public IPage<ShiftAssignment> pageWithStaff(PageQuery query) {
        Page<ShiftAssignment> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectShiftAssignmentPage(page, query.getKeyword());
    }

    @Override
    public boolean save(ShiftAssignment entity) {
        if (entity.getShiftId() == null || entity.getAssignDate() == null || entity.getStaffId() == null) {
            throw new BusinessException("班次、日期与员工均不能为空");
        }
        Long dup = lambdaQuery()
                .eq(ShiftAssignment::getShiftId, entity.getShiftId())
                .eq(ShiftAssignment::getAssignDate, entity.getAssignDate())
                .eq(ShiftAssignment::getStaffId, entity.getStaffId()).count();
        if (dup != null && dup > 0) {
            throw new BusinessException("该员工在此日期班次已排班");
        }
        return super.save(entity);
    }
}
