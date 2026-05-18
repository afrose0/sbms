package com.alif.sbms.controller;

import com.alif.sbms.dto.PaymentRequest;
import com.alif.sbms.dto.ReminderRequest;
import com.alif.sbms.model.Invoice;
import com.alif.sbms.model.Payment;
import com.alif.sbms.repository.InvoiceRepository;
import com.alif.sbms.repository.PaymentRepository;
import com.alif.sbms.repository.SubscriptionRepository;
import com.alif.sbms.service.BillingService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/billing")
public class BillingController {
    private final InvoiceRepository invoiceRepository;
    private final PaymentRepository paymentRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final BillingService billingService;

    public BillingController(InvoiceRepository invoiceRepository,
                             PaymentRepository paymentRepository,
                             SubscriptionRepository subscriptionRepository,
                             BillingService billingService) {
        this.invoiceRepository = invoiceRepository;
        this.paymentRepository = paymentRepository;
        this.subscriptionRepository = subscriptionRepository;
        this.billingService = billingService;
    }

    @GetMapping("/invoices")
    public List<Invoice> invoices(@RequestParam(required = false) Long subscriptionId) {
        if (subscriptionId != null) {
            return invoiceRepository.findBySubscription(subscriptionRepository.findById(subscriptionId).orElseThrow());
        }
        return invoiceRepository.findAll();
    }

    @PostMapping("/subscriptions/{subscriptionId}/invoice")
    public Invoice generateInvoice(@PathVariable Long subscriptionId) {
        return billingService.generateInvoice(subscriptionRepository.findById(subscriptionId).orElseThrow());
    }

    @PostMapping("/recurring")
    public List<Invoice> recurring() {
        return billingService.executeRecurringBilling();
    }

    @GetMapping("/payments")
    public List<Payment> payments() {
        return paymentRepository.findAll();
    }

    @PostMapping("/payments")
    public Payment pay(@RequestBody PaymentRequest request) {
        return billingService.processPayment(request.getInvoiceId(), request.isSuccess());
    }

    @PatchMapping("/payments/{paymentId}/refund")
    public Payment refund(@PathVariable Long paymentId) {
        return billingService.refund(paymentId);
    }

    @PostMapping("/reminders")
    public void reminder(@RequestBody ReminderRequest request) {
        billingService.sendPaymentReminder(request.getInvoiceId(), request.getMessage());
    }
}
