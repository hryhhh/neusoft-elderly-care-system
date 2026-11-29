package com.neusoft.elderlycare.annotation;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * 关键业务操作审计注解（PRD §7.8 / §8.3，P0-4）。
 *
 * 标注在审批、发布、确认、处置、导出、删除等入口，由 AuditAspect
 * 在方法成功返回后写入 audit_log（操作人/动作/业务ID/IP）。
 */
@Documented
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface Audit {

    /** 业务模块，如「费用管理」；留空则从请求 URI 自动推导 */
    String module() default "";

    /** 动作，如「审批通过」「发布」「导出」「删除」 */
    String action();

    /** 业务类型（表名或资源名）；留空则从请求 URI 自动推导 */
    String bizType() default "";
}
