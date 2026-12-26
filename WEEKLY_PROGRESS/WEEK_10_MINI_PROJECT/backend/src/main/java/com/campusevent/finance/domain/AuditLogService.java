package com.campusevent.finance.domain;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

@Service
public class AuditLogService {
    private final AuditLogRepository auditLogs;

    public AuditLogService(AuditLogRepository auditLogs) {
        this.auditLogs = auditLogs;
    }

    public void record(
            String action,
            String entityType,
            long entityId,
            String details) {
        Authentication authentication =
                SecurityContextHolder.getContext().getAuthentication();
        String adminEmail = authentication == null
                ? "system"
                : authentication.getName();
        auditLogs.save(new AuditLogEntity(
                adminEmail, action, entityType, entityId, details));
    }
}
