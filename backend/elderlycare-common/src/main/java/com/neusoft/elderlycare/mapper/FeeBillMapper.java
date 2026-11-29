package com.neusoft.elderlycare.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.neusoft.elderlycare.entity.FeeBill;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public interface FeeBillMapper extends BaseMapper<FeeBill> {
    IPage<FeeBill> selectFeeBillPage(Page<FeeBill> page, @Param("keyword") String keyword);

    /** P0-2：老人全部入住区间（退住日期取该次入住之后最早一次退住，口径同 v_open_occupancy） */
    List<Map<String, Object>> selectOccupancyIntervals(@Param("elderId") Long elderId,
                                                       @Param("monthEnd") LocalDate monthEnd);

    /** P0-2：老人实际消费（生效中的服务购买 × 服务项目单价），按服务聚合 */
    List<Map<String, Object>> selectMonthPurchases(@Param("elderId") Long elderId,
                                                   @Param("monthStart") LocalDate monthStart,
                                                   @Param("monthEnd") LocalDate monthEnd);

    /** P0-2：老人当前照护等级（护理费按档匹配 fee_item） */
    String selectCareLevel(@Param("elderId") Long elderId);
}
