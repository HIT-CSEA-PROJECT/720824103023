package com.campusevent.finance.api;

import com.campusevent.finance.admin.AdminEntity;
import com.campusevent.finance.admin.AdminRepository;
import com.campusevent.finance.security.JwtService;
import jakarta.validation.Valid;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.AuthenticationServiceException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;
    private final AdminRepository admins;
    private final PasswordEncoder passwordEncoder;

    public AuthController(
            AuthenticationManager authenticationManager,
            JwtService jwtService,
            AdminRepository admins,
            PasswordEncoder passwordEncoder) {
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
        this.admins = admins;
        this.passwordEncoder = passwordEncoder;
    }

    @PostMapping("/signup")
    public ApiModels.LoginResponse signup(
            @Valid @RequestBody ApiModels.SignupRequest request) {
        final String email = request.email().trim().toLowerCase();
        if (admins.findByEmailIgnoreCase(email).isPresent()) {
            throw ApiException.conflict("An account already exists for this email.");
        }
        admins.save(new AdminEntity(
                email,
                passwordEncoder.encode(request.password())));
        return new ApiModels.LoginResponse(
                jwtService.createToken(email),
                "Bearer",
                jwtService.getExpirationSeconds());
    }

    @PostMapping("/login")
    public ApiModels.LoginResponse login(
            @Valid @RequestBody ApiModels.LoginRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.email().trim().toLowerCase(),
                            request.password()));
        } catch (org.springframework.security.core.AuthenticationException exception) {
            throw new AuthenticationServiceException(
                    "Invalid email or password.", exception);
        }
        return new ApiModels.LoginResponse(
                jwtService.createToken(request.email().trim().toLowerCase()),
                "Bearer",
                jwtService.getExpirationSeconds());
    }

    @GetMapping("/me")
    public ApiModels.AdminResponse me(Authentication authentication) {
        return new ApiModels.AdminResponse(authentication.getName(), "ADMIN");
    }
}
