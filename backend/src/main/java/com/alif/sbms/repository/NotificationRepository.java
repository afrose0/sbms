package com.alif.sbms.repository;

import com.alif.sbms.model.AppUser;
import com.alif.sbms.model.Notification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface NotificationRepository extends JpaRepository<Notification, Long> {
    List<Notification> findByUserOrderBySentAtDesc(AppUser user);
}
