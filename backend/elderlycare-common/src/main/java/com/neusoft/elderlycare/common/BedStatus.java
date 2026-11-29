package com.neusoft.elderlycare.common;

import java.util.List;
import java.util.Map;

public final class BedStatus {
    public static final String FREE = "空闲";
    public static final String OCCUPIED = "占用";
    public static final String RESERVED = "预留";
    public static final String MAINTENANCE = "维修";

    public static final List<String> ALL = List.of(FREE, OCCUPIED, RESERVED, MAINTENANCE);
    public static final List<String> AVAILABLE = List.of(FREE, RESERVED);

    public static final Map<String, String> LEGACY_MAP = Map.of(
            "已入住", OCCUPIED,
            "维修中", MAINTENANCE);

    private BedStatus() {
    }

    public static String normalize(String status) {
        if (status == null) {
            return null;
        }
        return LEGACY_MAP.getOrDefault(status, status);
    }

    public static boolean isAvailable(String status) {
        return AVAILABLE.contains(normalize(status));
    }

    public static boolean isOccupied(String status) {
        return OCCUPIED.equals(normalize(status));
    }
}