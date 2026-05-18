package com.alif.sbms.service;

import com.alif.sbms.model.*;
import com.alif.sbms.repository.*;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class BillingService {
    private final UserRepository userRepository;
    private final PlanRepository planRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final InvoiceRepository invoiceRepository;
    private final PaymentRepository paymentRepository;
    private final NotificationService notificationService;
    private final AuditService auditService;

    public BillingService(UserRepository userRepository,
                          PlanRepository planRepository,
                          SubscriptionRepository subscriptionRepository,
                          InvoiceRepository invoiceRepository,
                          PaymentRepository paymentRepository,
                          NotificationService notificationService,
                          AuditService auditService) {
        this.userRepository = userRepository;
        this.planRepository = planRepository;
        this.subscriptionRepository = subscriptionRepository;
        this.invoiceRepository = invoiceRepository;
        this.paymentRepository = paymentRepository;
        this.notificationService = notificationService;
        this.auditService = auditService;
    }

    public Subscription subscribe(Long userId, Long planId) {
        AppUser user = userRepository.findById(userId).orElseThrow();
        Plan plan = planRepository.findById(planId).orElseThrow();

        Subscription subscription = new Subscription();
        subscription.setUser(user);
        subscription.setPlan(plan);
        subscription.setStatus(SubscriptionStatus.ACTIVE);
        subscription.setStartDate(LocalDate.now());
        subscription = subscriptionRepository.save(subscription);

        Invoice invoice = generateInvoice(subscription);
        notificationService.send(user, "Subscription activated",
                "Your " + plan.getName() + " subscription is active. Invoice #" + invoice.getId() + " is due.");
        auditService.record(user.getEmail(), "SUBSCRIBE", "Subscribed to plan " + plan.getName());
        return subscription;
    }

    public Invoice generateInvoice(Subscription subscription) {
        BigDecimal taxAmount = subscription.getPlan().getPrice()
                .multiply(subscription.getPlan().getTaxRate())
                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);

        Invoice invoice = new Invoice();
        invoice.setSubscription(subscription);
        invoice.setAmount(subscription.getPlan().getPrice().add(taxAmount));
        invoice.setDueDate(LocalDate.now().plusDays(7));
        invoice.setStatus(InvoiceStatus.DUE);
        return invoiceRepository.save(invoice);
    }

    public List<Invoice> executeRecurringBilling() {
        List<Subscription> activeSubscriptions = subscriptionRepository.findByStatus(SubscriptionStatus.ACTIVE);
        List<Invoice> invoices = activeSubscriptions.stream().map(this::generateInvoice).toList();
        activeSubscriptions.forEach(subscription -> notificationService.send(subscription.getUser(),
                "Invoice generated",
                "A new invoice has been generated for " + subscription.getPlan().getName() + "."));
        auditService.record("SYSTEM", "RECURRING_BILLING", "Generated " + invoices.size() + " invoices");
        return invoices;
    }

    public Payment processPayment(Long invoiceId, boolean success) {
        Invoice invoice = invoiceRepository.findById(invoiceId).orElseThrow();

        Payment payment = new Payment();
        payment.setInvoice(invoice);
        payment.setAmount(invoice.getAmount());
        payment.setTransactionId("TXN-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        payment.setPaymentStatus(success ? PaymentStatus.SUCCESS : PaymentStatus.FAILED);
        payment = paymentRepository.save(payment);

        invoice.setStatus(success ? InvoiceStatus.PAID : InvoiceStatus.DUE);
        invoiceRepository.save(invoice);

        AppUser user = invoice.getSubscription().getUser();
        notificationService.send(user,
                success ? "Payment successful" : "Payment failed",
                "Payment for invoice #" + invoice.getId() + " was " + payment.getPaymentStatus() + ".");
        auditService.record(user.getEmail(), "PAYMENT", "Invoice " + invoice.getId() + " " + payment.getPaymentStatus());
        return payment;
    }

    public Payment refund(Long paymentId) {
        Payment payment = paymentRepository.findById(paymentId).orElseThrow();
        payment.setPaymentStatus(PaymentStatus.REFUNDED);
        payment = paymentRepository.save(payment);
        payment.getInvoice().setStatus(InvoiceStatus.DUE);
        invoiceRepository.save(payment.getInvoice());
        auditService.record("FINANCE", "REFUND", "Refunded payment " + paymentId);
        return payment;
    }

    public void sendPaymentReminder(Long invoiceId, String message) {
        Invoice invoice = invoiceRepository.findById(invoiceId).orElseThrow();
        AppUser user = invoice.getSubscription().getUser();
        String body = message == null || message.isBlank()
                ? "Your internet subscription bill is due on " + invoice.getDueDate()
                + ". Please pay BDT " + invoice.getAmount() + "."
                : message;
        notificationService.send(user, "Payment reminder", body);
        auditService.record("FINANCE", "PAYMENT_REMINDER", "Sent reminder for invoice " + invoiceId);
    }

    public Subscription updateSubscriptionStatus(Long id, SubscriptionStatus status) {
        Subscription subscription = subscriptionRepository.findById(id).orElseThrow();
        subscription.setStatus(status);
        if (status == SubscriptionStatus.CANCELLED) {
            subscription.setEndDate(LocalDate.now());
        }
        auditService.record(subscription.getUser().getEmail(), "SUBSCRIPTION_STATUS", "Changed to " + status);
        return subscriptionRepository.save(subscription);
    }

    public Subscription changePlan(Long subscriptionId, Long planId) {
        Subscription subscription = subscriptionRepository.findById(subscriptionId).orElseThrow();
        Plan plan = planRepository.findById(planId).orElseThrow();
        subscription.setPlan(plan);
        auditService.record(subscription.getUser().getEmail(), "CHANGE_PLAN", "Changed to " + plan.getName());
        notificationService.send(subscription.getUser(), "Plan changed", "Your subscription plan is now " + plan.getName() + ".");
        return subscriptionRepository.save(subscription);
    }
}
