package com.neusoft.elderlycare.security;

import java.util.List;

public final class DataScopeContext {

    public static final String ALL = "ALL";
    public static final String ORG = "ORG";
    public static final String UNIT = "UNIT";
    public static final String SELF = "SELF";

    private static final ThreadLocal<Scope> HOLDER = new ThreadLocal<>();

    private DataScopeContext() {
    }

    public record Scope(Long userId, String dataScope, Long unitId, List<String> roleCodes) {
        public boolean isFamily() {
            return roleCodes != null && roleCodes.contains("R_FAMILY");
        }
    }

    public static void set(Long userId, String dataScope, Long unitId, List<String> roleCodes) {
        HOLDER.set(new Scope(userId, dataScope, unitId, roleCodes));
    }

    public static Scope current() {
        return HOLDER.get();
    }

    public static void clear() {
        HOLDER.remove();
    }
}