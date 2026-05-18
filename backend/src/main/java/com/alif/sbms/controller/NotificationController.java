package com.alif.sbms.controller;

import com.alif.sbms.model.Notification;
import com.alif.sbms.repository.NotificationRepository;
import com.alif.sbms.repository.UserRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {
    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;

    public NotificationController(NotificationRepository notificationRepository, UserRepository userRepository) {
        this.notificationRepository = notificationRepository;
        this.userRepository = userRepository;
    }

    @GetMapping
    public List<Notification> all(@RequestParam(required = false) Long userId) {
        if (userId != null) {
            return notificationRepository.findByUserOrderBySentAtDesc(userRepository.findById(userId).orElseThrow());
        }
        return notificationRepository.findAll();
    }
}
