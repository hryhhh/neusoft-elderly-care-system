package com.neusoft.elderlycare.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.List;

@Component
public class JwtTokenProvider {
    @Value("${jwt.secret}")
    private String secret;

    @Value("${jwt.expiration-minutes}")
    private long expirationMinutes;

    private SecretKey cachedKey;

    @PostConstruct
    public void init() {
        this.cachedKey = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
    }

    public String generateToken(String phone, String role) {
        return generateToken(phone, role, null, null, null);
    }

    public String generateToken(String phone, String role, Long userId, List<String> roleCodes, String dataScope) {
        return generateToken(phone, role, userId, roleCodes, dataScope, null);
    }

    public String generateToken(String phone, String role, Long userId, List<String> roleCodes, String dataScope,
            Long unitId) {
        Date now = new Date();
        Date expires = new Date(now.getTime() + expirationMinutes * 60_000L);
        var builder = Jwts.builder()
                .subject(phone)
                .claim("role", role)
                .issuedAt(now)
                .expiration(expires);
        if (userId != null) {
            builder.claim("uid", userId);
        }
        if (roleCodes != null) {
            builder.claim("role_codes", roleCodes);
        }
        if (dataScope != null) {
            builder.claim("data_scope", dataScope);
        }
        if (unitId != null) {
            builder.claim("unit_id", unitId);
        }
        return builder.signWith(cachedKey).compact();
    }

    public String getPhone(String token) {
        return claims(token).getSubject();
    }

    public String getRole(String token) {
        return claims(token).get("role", String.class);
    }

    public Long getUserId(String token) {
        Object uid = claims(token).get("uid");
        return uid == null ? null : Long.valueOf(uid.toString());
    }

    public String getDataScope(String token) {
        return claims(token).get("data_scope", String.class);
    }

    public Long getUnitId(String token) {
        Object unitId = claims(token).get("unit_id");
        return unitId == null ? null : Long.valueOf(unitId.toString());
    }

    public List<String> getRoleCodes(String token) {
        Object codes = claims(token).get("role_codes");
        if (codes instanceof List<?> list) {
            return list.stream().map(String::valueOf).toList();
        }
        return List.of();
    }

    public boolean validate(String token) {
        try {
            return claims(token).getExpiration().after(new Date());
        } catch (Exception e) {
            return false;
        }
    }

    private Claims claims(String token) {
        return Jwts.parser().verifyWith(cachedKey).build().parseSignedClaims(token).getPayload();
    }
}