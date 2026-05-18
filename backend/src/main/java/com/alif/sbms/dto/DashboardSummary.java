package com.alif.sbms.dto;

import java.math.BigDecimal;

public class DashboardSummary {
    private long users;
    private long plans;
    private long subscriptions;
    private long invoices;
    private long payments;
    private BigDecimal revenue;

    public DashboardSummary(long users, long plans, long subscriptions, long invoices, long payments, BigDecimal revenue) {
        this.users = users;
        this.plans = plans;
        this.subscriptions = subscriptions;
        this.invoices = invoices;
        this.payments = payments;
        this.revenue = revenue;
    }

    public long getUsers() { return users; }
    public long getPlans() { return plans; }
    public long getSubscriptions() { return subscriptions; }
    public long getInvoices() { return invoices; }
    public long getPayments() { return payments; }
    public BigDecimal getRevenue() { return revenue; }
}
