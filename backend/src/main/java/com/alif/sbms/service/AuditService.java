package com.alif.sbms.service;

import com.alif.sbms.model.AuditLog;
import com.alif.sbms.repository.AuditLogRepository;
import org.springframework.stereotype.Service;

@Service
public class AuditService {
    private final AuditLogRepository auditLogRepository;

    public AuditService(AuditLogRepository auditLogRepository) {
        this.auditLogRepository = auditLogRepository;
    }

    public void record(String actor, String action, String details) {
        auditLogRepository.save(new AuditLog(actor, action, details));
    }
}
