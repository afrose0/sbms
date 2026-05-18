package com.alif.sbms.controller;

import com.alif.sbms.model.AppUser;
import com.alif.sbms.repository.UserRepository;
import com.alif.sbms.service.AuditService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/users")
public class UserController {
    private final UserRepository userRepository;
    private final AuditService auditService;

    public UserController(UserRepository userRepository, AuditService auditService) {
        this.userRepository = userRepository;
        this.auditService = auditService;
    }

    @GetMapping
    public List<AppUser> all() {
        return userRepository.findAll();
    }

    @PutMapping("/{id}")
    public AppUser update(@PathVariable Long id, @RequestBody AppUser input) {
        AppUser user = userRepository.findById(id).orElseThrow();
        user.setName(input.getName());
        user.setRole(input.getRole());
        user.setEnabled(input.isEnabled());
        user.setMfaEnabled(input.isMfaEnabled());
        auditService.record("ADMIN", "UPDATE_USER", "Updated user " + user.getEmail());
        return userRepository.save(user);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        AppUser user = userRepository.findById(id).orElseThrow();
        user.setEnabled(false);
        userRepository.save(user);
        auditService.record("ADMIN", "DELETE_USER", "Deleted user " + user.getEmail());
    }
}
