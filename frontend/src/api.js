const API_BASE = "http://localhost:8080/api";

async function request(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, {
    headers: { "Content-Type": "application/json", ...(options.headers || {}) },
    ...options,
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(text || `Request failed: ${response.status}`);
  }

  const text = await response.text();
  return text ? JSON.parse(text) : null;
}

export const api = {
  login: (payload) => request("/auth/login", { method: "POST", body: JSON.stringify(payload) }),
  register: (payload) => request("/auth/register", { method: "POST", body: JSON.stringify(payload) }),
  summary: () => request("/reports/summary"),
  auditLogs: () => request("/reports/audit-logs"),
  users: () => request("/users"),
  updateUser: (id, payload) => request(`/users/${id}`, { method: "PUT", body: JSON.stringify(payload) }),
  deleteUser: (id) => request(`/users/${id}`, { method: "DELETE" }),
  plans: (activeOnly = false) => request(`/plans?activeOnly=${activeOnly}`),
  createPlan: (payload) => request("/plans", { method: "POST", body: JSON.stringify(payload) }),
  updatePlan: (id, payload) => request(`/plans/${id}`, { method: "PUT", body: JSON.stringify(payload) }),
  deletePlan: (id) => request(`/plans/${id}`, { method: "DELETE" }),
  subscriptions: (userId) => request(`/subscriptions${userId ? `?userId=${userId}` : ""}`),
  subscribe: (payload) => request("/subscriptions", { method: "POST", body: JSON.stringify(payload) }),
  setSubscriptionStatus: (id, status) => request(`/subscriptions/${id}/status?status=${status}`, { method: "PATCH" }),
  changePlan: (id, planId) => request(`/subscriptions/${id}/plan?planId=${planId}`, { method: "PATCH" }),
  invoices: () => request("/billing/invoices"),
  generateInvoice: (subscriptionId) => request(`/billing/subscriptions/${subscriptionId}/invoice`, { method: "POST" }),
  recurringBilling: () => request("/billing/recurring", { method: "POST" }),
  payments: () => request("/billing/payments"),
  pay: (invoiceId, success = true) => request("/billing/payments", { method: "POST", body: JSON.stringify({ invoiceId, success }) }),
  refund: (paymentId) => request(`/billing/payments/${paymentId}/refund`, { method: "PATCH" }),
  sendReminder: (invoiceId, message = "") => request("/billing/reminders", { method: "POST", body: JSON.stringify({ invoiceId, message }) }),
  notifications: (userId) => request(`/notifications${userId ? `?userId=${userId}` : ""}`),
};
