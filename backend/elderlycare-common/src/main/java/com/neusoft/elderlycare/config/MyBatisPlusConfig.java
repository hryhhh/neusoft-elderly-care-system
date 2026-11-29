package com.neusoft.elderlycare.config;

import com.baomidou.mybatisplus.extension.plugins.MybatisPlusInterceptor;
import com.baomidou.mybatisplus.extension.plugins.inner.DataPermissionInterceptor;
import com.baomidou.mybatisplus.extension.plugins.inner.PaginationInnerInterceptor;
import com.baomidou.mybatisplus.core.handlers.MetaObjectHandler;
import com.neusoft.elderlycare.security.DataScopeHandler;
import org.apache.ibatis.reflection.MetaObject;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDateTime;

@Configuration
public class MyBatisPlusConfig {
    @Bean
    public MybatisPlusInterceptor mybatisPlusInterceptor(DataScopeHandler dataScopeHandler) {
        MybatisPlusInterceptor interceptor = new MybatisPlusInterceptor();
        interceptor.addInnerInterceptor(new DataPermissionInterceptor(dataScopeHandler));
        interceptor.addInnerInterceptor(new PaginationInnerInterceptor());
        return interceptor;
    }

    @Bean
    public MetaObjectHandler metaObjectHandler() {
        return new MetaObjectHandler() {
            @Override
            public void insertFill(MetaObject metaObject) {
                strictInsertFill(metaObject, "createTime", LocalDateTime.class, LocalDateTime.now());
                strictInsertFill(metaObject, "updateTime", LocalDateTime.class, LocalDateTime.now());
                strictInsertFill(metaObject, "deleted", Integer.class, 0);
                // P0-4 审计留痕：操作人从登录态（JWT → DataScopeContext）自动填充
                Long operator = currentUserId();
                if (operator != null) {
                    strictInsertFill(metaObject, "createdBy", Long.class, operator);
                    strictInsertFill(metaObject, "updatedBy", Long.class, operator);
                }
            }

            @Override
            public void updateFill(MetaObject metaObject) {
                strictUpdateFill(metaObject, "updateTime", LocalDateTime.class, LocalDateTime.now());
                Long operator = currentUserId();
                if (operator != null) {
                    strictUpdateFill(metaObject, "updatedBy", Long.class, operator);
                }
            }

            private Long currentUserId() {
                try {
                    com.neusoft.elderlycare.security.DataScopeContext.Scope scope =
                            com.neusoft.elderlycare.security.DataScopeContext.current();
                    return scope == null ? null : scope.userId();
                } catch (Exception e) {
                    return null;
                }
            }
        };
    }
}