package com.alif.sbms.controller;

import com.alif.sbms.dto.SubscribeRequest;
import com.alif.sbms.model.Subscription;
import com.alif.sbms.model.SubscriptionStatus;
import com.alif.sbms.repository.SubscriptionRepository;
import com.alif.sbms.repository.UserRepository;
import com.alif.sbms.service.BillingService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/subscriptions")
public class SubscriptionController {
    private final SubscriptionRepository subscriptionRepository;
    private final UserRepository userRepository;
    private final BillingService billingService;

    public SubscriptionController(SubscriptionRepository subscriptionRepository, UserRepository userRepository, BillingService billingService) {
        this.subscriptionRepository = subscriptionRepository;
        this.userRepository = userRepository;
        this.billingService = billingService;
    }

    @GetMapping
    public List<Subscription> all(@RequestParam(required = false) Long userId) {
        if (userId != null) {
            return subscriptionRepository.findByUser(userRepository.findById(userId).orElseThrow());
        }
        return subscriptionRepository.findAll();
    }

    @PostMapping
    public Subscription subscribe(@RequestBody SubscribeRequest request) {
        return billingService.subscribe(request.getUserId(), request.getPlanId());
    }

    @PatchMapping("/{id}/status")
    public Subscription status(@PathVariable Long id, @RequestParam SubscriptionStatus status) {
        return billingService.updateSubscriptionStatus(id, status);
    }

    @PatchMapping("/{id}/plan")
    public Subscription plan(@PathVariable Long id, @RequestParam Long planId) {
        return billingService.changePlan(id, planId);
    }
}
