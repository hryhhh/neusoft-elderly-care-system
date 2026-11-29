package com.neusoft.elderlycare.gateway;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.List;

/**
 * 网关全局 JWT 鉴权过滤器（P0-1）。
 *
 * 除白名单（登录/注册/预检）外，所有经过网关的请求必须携带有效 JWT，
 * 否则返回 401。业务服务的 Spring Security 过滤器继续做角色/权限校验，
 * 网关侧保证「未认证请求不出网关」，与 §8.2 统一登录要求一致。
 */
@Component
public class JwtAuthGlobalFilter implements GlobalFilter, Ordered {

    /** 免鉴权路径：登录、注册（前缀匹配） */
    private static final List<String> WHITELIST = List.of("/api/auth/login", "/api/auth/register");

    private final SecretKey key;

    public JwtAuthGlobalFilter(@Value("${jwt.secret}") String secret) {
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        // CORS 预检与白名单放行
        if (request.getMethod() == HttpMethod.OPTIONS) {
            return chain.filter(exchange);
        }
        String path = request.getURI().getRawPath();
        for (String allowed : WHITELIST) {
            if (path.startsWith(allowed)) {
                return chain.filter(exchange);
            }
        }
        String authorization = request.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        if (authorization == null || !authorization.startsWith("Bearer ")
                || !validate(authorization.substring(7))) {
            return unauthorized(exchange);
        }
        return chain.filter(exchange);
    }

    private boolean validate(String token) {
        try {
            var claims = Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload();
            return claims.getExpiration().after(new Date());
        } catch (Exception e) {
            return false;
        }
    }

    private Mono<Void> unauthorized(ServerWebExchange exchange) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(HttpStatus.UNAUTHORIZED);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        byte[] body = "{\"code\":401,\"message\":\"未登录或登录已过期\"}".getBytes(StandardCharsets.UTF_8);
        DataBuffer buffer = response.bufferFactory().wrap(body);
        return response.writeWith(Mono.just(buffer));
    }

    /** 早于路由转发过滤执行，确保无效请求不出网关 */
    @Override
    public int getOrder() {
        return -100;
    }
}
