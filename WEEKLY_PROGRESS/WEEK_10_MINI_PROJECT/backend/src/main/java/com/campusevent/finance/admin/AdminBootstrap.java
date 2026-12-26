package com.campusevent.finance.admin;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class AdminBootstrap implements CommandLineRunner {
    private final AdminRepository admins;
    private final PasswordEncoder passwordEncoder;
    private final String email;
    private final String password;

    public AdminBootstrap(
            AdminRepository admins,
            PasswordEncoder passwordEncoder,
            @Value("${app.bootstrap-admin.email:}") String email,
            @Value("${app.bootstrap-admin.password:}") String password) {
        this.admins = admins;
        this.passwordEncoder = passwordEncoder;
        this.email = email.trim().toLowerCase();
        this.password = password;
    }

    @Override
    public void run(String... args) {
        if (admins.count() != 0) {
            return;
        }
        if (email.isBlank() || password.length() < 12) {
            throw new IllegalStateException(
                    "Set ADMIN_EMAIL and an ADMIN_PASSWORD with at least 12 characters "
                            + "to bootstrap the first admin.");
        }
        admins.save(new AdminEntity(email, passwordEncoder.encode(password)));
    }
}
