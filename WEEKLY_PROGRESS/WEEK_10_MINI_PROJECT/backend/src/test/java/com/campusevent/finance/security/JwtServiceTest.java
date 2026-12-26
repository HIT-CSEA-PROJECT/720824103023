package com.campusevent.finance.security;

import io.jsonwebtoken.JwtException;
import org.junit.jupiter.api.Test;

import java.util.Base64;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class JwtServiceTest {
    private final JwtService service = new JwtService(
            Base64.getEncoder().encodeToString(new byte[32]),
            30);

    @Test
    void issuesShortLivedTokenForAdminSubject() {
        String token = service.createToken("admin@example.edu");

        assertEquals("admin@example.edu", service.subject(token));
        assertTrue(service.isValid(token, "admin@example.edu"));
        assertTrue(!service.isValid(token, "other@example.edu"));
    }

    @Test
    void rejectsTamperedToken() {
        String token = service.createToken("admin@example.edu");
        String[] segments = token.split("\\.");
        String payload = segments[1];
        char replacement = payload.charAt(0) == 'A' ? 'B' : 'A';
        String tampered = segments[0] + "."
                + replacement + payload.substring(1) + "."
                + segments[2];

        assertThrows(JwtException.class, () -> service.subject(tampered));
    }
}
