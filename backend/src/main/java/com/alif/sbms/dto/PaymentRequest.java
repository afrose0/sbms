package com.alif.sbms.dto;

public class PaymentRequest {
    private Long invoiceId;
    private boolean success = true;

    public Long getInvoiceId() { return invoiceId; }
    public void setInvoiceId(Long invoiceId) { this.invoiceId = invoiceId; }
    public boolean isSuccess() { return success; }
    public void setSuccess(boolean success) { this.success = success; }
}
