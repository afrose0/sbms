package com.alif.sbms.repository;

import com.alif.sbms.model.AppUser;
import com.alif.sbms.model.Subscription;
import com.alif.sbms.model.SubscriptionStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SubscriptionRepository extends JpaRepository<Subscription, Long> {
    List<Subscription> findByUser(AppUser user);
    List<Subscription> findByStatus(SubscriptionStatus status);
}
