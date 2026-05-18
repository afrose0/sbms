package com.alif.sbms.dto;

public class ReminderRequest {
    private Long invoiceId;
    private String message;

    public Long getInvoiceId() { return invoiceId; }
    public void setInvoiceId(Long invoiceId) { this.invoiceId = invoiceId; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
}
