package com.alif.sbms.controller;

import com.alif.sbms.dto.LoginRequest;
import com.alif.sbms.dto.RegisterRequest;
import com.alif.sbms.model.AppUser;
import com.alif.sbms.repository.UserRepository;
import com.alif.sbms.service.AuditService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final UserRepository userRepository;
    private final AuditService auditService;

    public AuthController(UserRepository userRepository, AuditService auditService) {
        this.userRepository = userRepository;
        this.auditService = auditService;
    }

    @PostMapping("/register")
    public AppUser register(@RequestBody RegisterRequest request) {
        userRepository.findByEmail(request.getEmail()).ifPresent(user -> {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email already exists");
        });

        AppUser user = new AppUser();
        user.setName(request.getName());
        user.setEmail(request.getEmail());
        user.setPasswordHash(request.getPassword());
        user.setRole(request.getRole());
        AppUser saved = userRepository.save(user);
        auditService.record(saved.getEmail(), "REGISTER", "Registered as " + saved.getRole());
        return saved;
    }

    @PostMapping("/login")
    public AppUser login(@RequestBody LoginRequest request) {
        AppUser user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password"));
        if (!user.isEnabled() || !user.getPasswordHash().equals(request.getPassword())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password");
        }
        if (request.getRole() != null && !request.getRole().isBlank()
                && !user.getRole().name().equals(request.getRole())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Selected role does not match this account");
        }
        auditService.record(user.getEmail(), "LOGIN", "User logged in");
        return user;
    }

    @GetMapping("/demo-accounts")
    public Map<String, String> demoAccounts() {
        return Map.of(
                "admin", "admin@sbms.local / admin123",
                "customer", "customer@sbms.local / customer123",
                "finance", "finance@sbms.local / finance123"
        );
    }
}
