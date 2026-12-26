package com.campusevent.finance.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.time.Instant;
import java.util.Date;

@Service
public class JwtService {
    private final SecretKey key;
    private final long expirationMinutes;

    public JwtService(
            @Value("${app.jwt.secret-base64}") String secretBase64,
            @Value("${app.jwt.expiration-minutes}") long expirationMinutes) {
        byte[] secret = Decoders.BASE64.decode(secretBase64);
        if (secret.length < 32) {
            throw new IllegalArgumentException(
                    "JWT_SECRET_BASE64 must decode to at least 32 bytes.");
        }
        if (expirationMinutes < 1 || expirationMinutes > 1440) {
            throw new IllegalArgumentException(
                    "JWT_EXPIRATION_MINUTES must be between 1 and 1440.");
        }
        this.key = Keys.hmacShaKeyFor(secret);
        this.expirationMinutes = expirationMinutes;
    }

    public String createToken(String subject) {
        Instant issuedAt = Instant.now();
        Instant expiresAt = issuedAt.plusSeconds(expirationMinutes * 60);
        return Jwts.builder()
                .subject(subject)
                .issuedAt(Date.from(issuedAt))
                .expiration(Date.from(expiresAt))
                .signWith(key)
                .compact();
    }

    public String subject(String token) {
        return claims(token).getSubject();
    }

    public boolean isValid(String token, String expectedSubject) {
        Claims tokenClaims = claims(token);
        return expectedSubject.equalsIgnoreCase(tokenClaims.getSubject())
                && tokenClaims.getExpiration().after(new Date());
    }

    private Claims claims(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public long getExpirationSeconds() {
        return expirationMinutes * 60;
    }
}
