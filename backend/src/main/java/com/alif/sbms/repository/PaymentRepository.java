package com.alif.sbms.repository;

import com.alif.sbms.model.Payment;
import com.alif.sbms.model.PaymentStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    List<Payment> findByPaymentStatus(PaymentStatus status);
}
