package com.alif.sbms.service;

import com.alif.sbms.model.AppUser;
import com.alif.sbms.model.Notification;
import com.alif.sbms.repository.NotificationRepository;
import org.springframework.stereotype.Service;

@Service
public class NotificationService {
    private final NotificationRepository notificationRepository;

    public NotificationService(NotificationRepository notificationRepository) {
        this.notificationRepository = notificationRepository;
    }

    public Notification send(AppUser user, String subject, String message) {
        Notification notification = new Notification();
        notification.setUser(user);
        notification.setSubject(subject);
        notification.setMessage(message);
        return notificationRepository.save(notification);
    }
}
