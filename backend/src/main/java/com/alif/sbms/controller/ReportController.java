package com.alif.sbms.controller;

import com.alif.sbms.dto.DashboardSummary;
import com.alif.sbms.model.AuditLog;
import com.alif.sbms.model.PaymentStatus;
import com.alif.sbms.repository.*;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/reports")
public class ReportController {
    private final UserRepository userRepository;
    private final PlanRepository planRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final InvoiceRepository invoiceRepository;
    private final PaymentRepository paymentRepository;
    private final AuditLogRepository auditLogRepository;

    public ReportController(UserRepository userRepository,
                            PlanRepository planRepository,
                            SubscriptionRepository subscriptionRepository,
                            InvoiceRepository invoiceRepository,
                            PaymentRepository paymentRepository,
                            AuditLogRepository auditLogRepository) {
        this.userRepository = userRepository;
        this.planRepository = planRepository;
        this.subscriptionRepository = subscriptionRepository;
        this.invoiceRepository = invoiceRepository;
        this.paymentRepository = paymentRepository;
        this.auditLogRepository = auditLogRepository;
    }

    @GetMapping("/summary")
    public DashboardSummary summary() {
        BigDecimal revenue = paymentRepository.findByPaymentStatus(PaymentStatus.SUCCESS)
                .stream()
                .map(payment -> payment.getAmount() == null ? BigDecimal.ZERO : payment.getAmount())
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return new DashboardSummary(
                userRepository.count(),
                planRepository.count(),
                subscriptionRepository.count(),
                invoiceRepository.count(),
                paymentRepository.count(),
                revenue
        );
    }

    @GetMapping("/audit-logs")
    public List<AuditLog> auditLogs() {
        return auditLogRepository.findTop50ByOrderByCreatedAtDesc();
    }
}
