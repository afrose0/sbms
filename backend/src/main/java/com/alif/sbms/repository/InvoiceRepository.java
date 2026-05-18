package com.alif.sbms.repository;

import com.alif.sbms.model.Invoice;
import com.alif.sbms.model.InvoiceStatus;
import com.alif.sbms.model.Subscription;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface InvoiceRepository extends JpaRepository<Invoice, Long> {
    List<Invoice> findBySubscription(Subscription subscription);
    List<Invoice> findByStatus(InvoiceStatus status);
}
