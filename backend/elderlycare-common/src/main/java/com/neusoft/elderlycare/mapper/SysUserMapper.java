package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.neusoft.elderlycare.entity.SysUser;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

public interface SysUserMapper extends BaseMapper<SysUser> {

    /** P0-5：按角色编码查询启用账号（id/姓名/护理单元），用于事件按等级圈定接收人 */
    @Select("SELECT u.id, u.name, u.unit_id AS unitId FROM sys_user u "
            + "JOIN user_role ur ON ur.user_id = u.id AND ur.deleted = 0 "
            + "JOIN sys_role r ON r.id = ur.role_id AND r.deleted = 0 "
            + "WHERE r.role_code = #{roleCode} AND u.deleted = 0 "
            + "AND (u.enabled IS NULL OR u.enabled = 1)")
    List<Map<String, Object>> selectUsersByRoleCode(String roleCode);
}
