import React, { useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import { api } from "./api";
import "./styles.css";

const emptyPlan = {
  name: "",
  description: "",
  price: 0,
  billingCycle: "MONTHLY",
  taxRate: 0,
  active: true,
};

const emptyUser = {
  name: "",
  email: "",
  password: "",
  role: "CUSTOMER",
};

function App() {
  const [user, setUser] = useState(() => JSON.parse(localStorage.getItem("sbmsUser") || "null"));
  const [login, setLogin] = useState({ email: "admin@sbms.local", password: "admin123", role: "ADMIN" });
  const [error, setError] = useState("");

  async function handleLogin(event) {
    event.preventDefault();
    setError("");
    try {
      const signedIn = await api.login(login);
      localStorage.setItem("sbmsUser", JSON.stringify(signedIn));
      setUser(signedIn);
    } catch (err) {
      setError("Login failed. Check that the backend is running and the account is valid.");
    }
  }

  if (!user) {
    return (
      <main className="login-shell">
        <section className="login-panel">
          <div>
            <p className="eyebrow">SBMS</p>
            <h1>Subscription and Billing Management System</h1>
            <p className="muted">Internet service provider billing and subscription portal.</p>
          </div>
          <form onSubmit={handleLogin} className="stack">
            <label>Role
              <select value={login.role} onChange={(e) => setLogin({ ...login, role: e.target.value })}>
                <option value="ADMIN">Admin</option>
                <option value="CUSTOMER">Customer</option>
                <option value="FINANCE_OFFICER">Finance Officer</option>
              </select>
            </label>
            <label>Email<input value={login.email} onChange={(e) => setLogin({ ...login, email: e.target.value })} /></label>
            <label>Password<input type="password" value={login.password} onChange={(e) => setLogin({ ...login, password: e.target.value })} /></label>
            {error && <p className="error">{error}</p>}
            <button type="submit">Sign in</button>
          </form>
        </section>
      </main>
    );
  }

  return <Dashboard user={user} onLogout={() => { localStorage.removeItem("sbmsUser"); setUser(null); }} />;
}

function Dashboard({ user, onLogout }) {
  const [tab, setTab] = useState(user.role === "CUSTOMER" ? "customer" : "overview");
  const isAdmin = user.role === "ADMIN";
  const isFinance = user.role === "FINANCE_OFFICER";
  const tabs = [
    { id: "overview", label: "Overview" },
    ...(isAdmin ? [{ id: "admin", label: "Admin" }] : []),
    { id: "customer", label: user.role === "CUSTOMER" ? "My Account" : "Subscriptions" },
    ...(isAdmin || isFinance ? [{ id: "finance", label: "Finance" }] : []),
  ];

  return (
    <main className="app-shell">
      <header className="topbar">
        <div className="brand-block">
          <p className="eyebrow">SBMS</p>
          <h2>{user.name}</h2>
          <p className="muted">{user.role.replace("_", " ")}</p>
        </div>
        <WorkTabs tabs={tabs} active={tab} onChange={setTab} variant="primary" />
        <button className="secondary signout" onClick={onLogout}>Sign out</button>
      </header>
      <section className="workspace">
        {tab === "overview" && <Overview />}
        {tab === "admin" && <AdminPanel />}
        {tab === "customer" && <CustomerPanel user={user} />}
        {tab === "finance" && <FinancePanel />}
      </section>
    </main>
  );
}

function Overview() {
  const [summary, setSummary] = useState(null);
  const [logs, setLogs] = useState([]);
  const [section, setSection] = useState("stats");

  useEffect(() => {
    api.summary().then(setSummary);
    api.auditLogs().then(setLogs);
  }, []);

  return (
    <div className="stack">
      <Header title="System Overview" subtitle="Operational snapshot for the SBMS lab build." />
      <WorkTabs
        tabs={[
          { id: "stats", label: "Stats" },
          { id: "audit", label: "Audit Logs" },
        ]}
        active={section}
        onChange={setSection}
      />
      {section === "stats" && summary && (
        <div className="metric-grid">
          <Metric label="Users" value={summary.users} />
          <Metric label="Plans" value={summary.plans} />
          <Metric label="Subscriptions" value={summary.subscriptions} />
          <Metric label="Invoices" value={summary.invoices} />
          <Metric label="Payments" value={summary.payments} />
          <Metric label="Revenue" value={`BDT ${Number(summary.revenue).toFixed(2)}`} />
        </div>
      )}
      {section === "audit" && <Table title="Recent Audit Logs" rows={logs} columns={["actor", "action", "details", "createdAt"]} />}
    </div>
  );
}

function AdminPanel() {
  const [section, setSection] = useState("users");
  const [users, setUsers] = useState([]);
  const [plans, setPlans] = useState([]);
  const [subscriptions, setSubscriptions] = useState([]);
  const [invoices, setInvoices] = useState([]);
  const [payments, setPayments] = useState([]);
  const [plan, setPlan] = useState(emptyPlan);
  const [newUser, setNewUser] = useState(emptyUser);
  const [confirmation, setConfirmation] = useState(null);

  const load = () => {
    api.users().then((items) => setUsers(items.filter((item) => item.enabled)));
    api.plans(true).then(setPlans);
    api.subscriptions().then(setSubscriptions);
    api.invoices().then(setInvoices);
    api.payments().then(setPayments);
  };

  useEffect(load, []);

  async function savePlan(event) {
    event.preventDefault();
    await api.createPlan(plan);
    setPlan(emptyPlan);
    load();
  }

  async function createUser(event) {
    event.preventDefault();
    await api.register(newUser);
    setNewUser(emptyUser);
    load();
  }

  async function deleteUser(userToDelete) {
    await api.deleteUser(userToDelete.id);
    setUsers((currentUsers) => currentUsers.filter((item) => item.id !== userToDelete.id));
    setSubscriptions((currentSubscriptions) => currentSubscriptions.filter((item) => item.user?.id !== userToDelete.id));
    setInvoices((currentInvoices) => currentInvoices.filter((item) => item.subscription?.user?.id !== userToDelete.id));
    setPayments((currentPayments) => currentPayments.filter((item) => item.invoice?.subscription?.user?.id !== userToDelete.id));
  }

  function requestDeletePlan(planToDelete) {
    setConfirmation({
      title: "Delete Plan",
      message: `Do you really want to delete ${planToDelete.name}? It will be removed from available subscription plans.`,
      confirmLabel: "Delete Plan",
      onConfirm: async () => {
        await api.deletePlan(planToDelete.id);
        setPlans((currentPlans) => currentPlans.filter((item) => item.id !== planToDelete.id));
      },
    });
  }

  async function confirmDelete() {
    if (!confirmation) return;
    await confirmation.onConfirm();
    setConfirmation(null);
  }

  return (
    <div className="stack">
      <Header title="Admin Management" subtitle="Create customers and finance officers, manage plans, and monitor the system." />
      <WorkTabs
        tabs={[
          { id: "users", label: "User Management" },
          { id: "plans", label: "Plans" },
          { id: "subscriptions", label: "Subscriptions" },
          { id: "invoices", label: "Invoices" },
          { id: "payments", label: "Payments" },
        ]}
        active={section}
        onChange={setSection}
      />
      {section === "users" && (
        <>
          <section className="panel">
            <h3>Create User</h3>
            <form className="form-grid user-form" onSubmit={createUser}>
              <input placeholder="Full name" value={newUser.name} onChange={(e) => setNewUser({ ...newUser, name: e.target.value })} />
              <input placeholder="Email" value={newUser.email} onChange={(e) => setNewUser({ ...newUser, email: e.target.value })} />
              <input placeholder="Password" value={newUser.password} onChange={(e) => setNewUser({ ...newUser, password: e.target.value })} />
              <select value={newUser.role} onChange={(e) => setNewUser({ ...newUser, role: e.target.value })}>
                <option value="CUSTOMER">Customer</option>
                <option value="FINANCE_OFFICER">Finance Officer</option>
              </select>
              <button type="submit">Create User</button>
            </form>
          </section>
          <ActionTable
            title="Users"
            rows={users}
            columns={["id", "name", "email", "role", "enabled", "mfaEnabled"]}
            renderExtra={(row) => (
              <button className="danger" disabled={row.role === "ADMIN"} onClick={() => deleteUser(row)}>
                Delete
              </button>
            )}
          />
        </>
      )}
      {section === "plans" && (
        <>
          <section className="panel">
            <h3>Create Plan</h3>
            <form className="form-grid" onSubmit={savePlan}>
              <label>Plan Name
                <input placeholder="Example: Home 20 Mbps" value={plan.name} onChange={(e) => setPlan({ ...plan, name: e.target.value })} />
              </label>
              <label>Description
                <input placeholder="Example: 20 Mbps unlimited internet" value={plan.description} onChange={(e) => setPlan({ ...plan, description: e.target.value })} />
              </label>
              <label>Subscription Amount (BDT)
                <input type="number" min="0" placeholder="Example: 1200" value={plan.price} onChange={(e) => setPlan({ ...plan, price: Number(e.target.value) })} />
              </label>
              <label>Billing Cycle
                <select value={plan.billingCycle} onChange={(e) => setPlan({ ...plan, billingCycle: e.target.value })}>
                  <option value="MONTHLY">Monthly</option>
                  <option value="QUARTERLY">Quarterly</option>
                  <option value="YEARLY">Yearly</option>
                </select>
              </label>
              <label>Tax Rate (%)
                <input type="number" min="0" placeholder="Example: 5" value={plan.taxRate} onChange={(e) => setPlan({ ...plan, taxRate: Number(e.target.value) })} />
              </label>
              <button type="submit">Create</button>
            </form>
          </section>
          <ActionTable
            title="Available Plans"
            rows={plans}
            columns={["id", "name", "price", "billingCycle", "taxRate", "active"]}
            renderExtra={(row) => (
              <button className="danger" onClick={() => requestDeletePlan(row)}>Delete</button>
            )}
          />
        </>
      )}
      {section === "subscriptions" && (
        <ActionTable
          title="Monitor Subscriptions"
          rows={subscriptions}
          columns={["id", "user", "plan", "status", "startDate", "endDate"]}
          renderExtra={(row) => (
            <div className="row-actions">
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "ACTIVE"); load(); }}>Activate</button>
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "PAUSED"); load(); }}>Pause</button>
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "CANCELLED"); load(); }}>Cancel</button>
            </div>
          )}
        />
      )}
      {section === "invoices" && (
        <ActionTable
          title="Monitor Invoices"
          rows={invoices}
          columns={["id", "subscription", "amount", "dueDate", "status"]}
          renderExtra={(row) => row.status !== "PAID" && <button onClick={async () => { await api.sendReminder(row.id); load(); }}>Send Reminder</button>}
        />
      )}
      {section === "payments" && (
        <ActionTable
          title="Monitor Payments"
          rows={payments}
          columns={["id", "transactionId", "amount", "paymentStatus", "paymentDate"]}
          renderExtra={(row) => row.paymentStatus === "SUCCESS" && <button onClick={async () => { await api.refund(row.id); load(); }}>Refund</button>}
        />
      )}
      {confirmation && (
        <ConfirmationModal
          title={confirmation.title}
          message={confirmation.message}
          confirmLabel={confirmation.confirmLabel}
          onCancel={() => setConfirmation(null)}
          onConfirm={confirmDelete}
        />
      )}
    </div>
  );
}

function CustomerPanel({ user }) {
  const [section, setSection] = useState("plans");
  const [plans, setPlans] = useState([]);
  const [users, setUsers] = useState([]);
  const [subscriptions, setSubscriptions] = useState([]);
  const [invoices, setInvoices] = useState([]);
  const [notifications, setNotifications] = useState([]);
  const [selectedPlan, setSelectedPlan] = useState(null);

  const load = () => {
    api.plans(true).then(setPlans);
    api.users().then(setUsers);
    api.subscriptions(user.role === "CUSTOMER" ? user.id : undefined).then(setSubscriptions);
    api.invoices().then(setInvoices);
    api.notifications(user.role === "CUSTOMER" ? user.id : undefined).then(setNotifications);
  };

  useEffect(load, [user.id, user.role]);

  const subscriptionIds = useMemo(() => new Set(subscriptions.map((item) => item.id)), [subscriptions]);
  const myInvoices = invoices.filter((invoice) => subscriptionIds.has(invoice.subscription?.id));
  const customers = users.filter((item) => item.role === "CUSTOMER" && item.enabled);
  const isCustomer = user.role === "CUSTOMER";

  return (
    <div className="stack">
      <Header
        title={isCustomer ? "Customer Portal" : "Subscription Management"}
        subtitle={isCustomer
          ? "Browse plans, subscribe, manage subscriptions, and pay invoices."
          : "Select a customer, review the plan, and create the subscription for that customer."}
      />
      <WorkTabs
        tabs={[
          { id: "plans", label: "Plans", count: plans.length },
          { id: "subscriptions", label: isCustomer ? "My Subscriptions" : "Customer Subscriptions", count: subscriptions.length },
          { id: "invoices", label: isCustomer ? "My Invoices" : "Customer Invoices", count: myInvoices.length },
          { id: "notifications", label: "Notifications", count: notifications.length },
        ]}
        active={section}
        onChange={setSection}
      />
      {section === "plans" && (
        <div className="card-grid">
          {plans.map((plan) => (
            <article className="plan-card" key={plan.id}>
              <div>
                <h3>{plan.name}</h3>
                <p>{plan.description}</p>
              </div>
              <strong>BDT {Number(plan.price).toFixed(2)}</strong>
              <button onClick={() => setSelectedPlan(plan)}>Subscribe</button>
            </article>
          ))}
        </div>
      )}
      {selectedPlan && (
        <SubscriptionModal
          actor={user}
          customers={customers}
          plan={selectedPlan}
          onClose={() => setSelectedPlan(null)}
          onConfirm={async (customerId) => {
            await api.subscribe({ userId: customerId, planId: selectedPlan.id });
            setSelectedPlan(null);
            load();
          }}
        />
      )}
      {section === "subscriptions" && (
        <ActionTable
          title={isCustomer ? "My Subscriptions" : "Customer Subscriptions"}
          rows={subscriptions}
          columns={isCustomer
            ? ["id", "plan", "status", "startDate", "endDate"]
            : ["id", "user", "plan", "status", "startDate", "endDate"]}
          renderExtra={(row) => (
            <div className="row-actions">
              <select value="" onChange={async (e) => { if (e.target.value) { await api.changePlan(row.id, e.target.value); load(); } }}>
                <option value="">Upgrade plan</option>
                {plans.filter((plan) => Number(plan.price) > Number(row.plan?.price || 0)).map((plan) => (
                  <option key={plan.id} value={plan.id}>{plan.name}</option>
                ))}
              </select>
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "PAUSED"); load(); }}>Pause</button>
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "ACTIVE"); load(); }}>Resume</button>
              <button onClick={async () => { await api.setSubscriptionStatus(row.id, "CANCELLED"); load(); }}>Cancel</button>
            </div>
          )}
        />
      )}
      {section === "invoices" && (
        <ActionTable
          title={isCustomer ? "My Invoices" : "Customer Invoices"}
          rows={myInvoices}
          columns={isCustomer
            ? ["id", "amount", "dueDate", "status"]
            : ["id", "subscription", "amount", "dueDate", "status"]}
          renderExtra={(row) => <button onClick={async () => { await api.pay(row.id, true); load(); }}>Pay</button>}
        />
      )}
      {section === "notifications" && <Table title="Notifications" rows={notifications} columns={["subject", "message", "sentAt"]} />}
    </div>
  );
}

function SubscriptionModal({ actor, customers, plan, onClose, onConfirm }) {
  const [query, setQuery] = useState("");
  const [selectedCustomer, setSelectedCustomer] = useState(actor.role === "CUSTOMER" ? actor : null);
  const isStaff = actor.role !== "CUSTOMER";
  const suggestions = customers
    .filter((customer) => `${customer.name} ${customer.email}`.toLowerCase().includes(query.toLowerCase()))
    .slice(0, 6);

  async function submit(event) {
    event.preventDefault();
    if (!selectedCustomer) return;
    await onConfirm(selectedCustomer.id);
  }

  return (
    <div className="modal-backdrop" role="dialog" aria-modal="true">
      <section className="modal">
        <div className="panel-header">
          <h3>Confirm Subscription</h3>
          <button className="secondary" onClick={onClose}>Close</button>
        </div>
        <form className="stack" onSubmit={submit}>
          {isStaff && (
            <label>Customer
              <input
                placeholder="Search by customer name or email"
                value={selectedCustomer ? `${selectedCustomer.name} - ${selectedCustomer.email}` : query}
                onChange={(event) => {
                  setSelectedCustomer(null);
                  setQuery(event.target.value);
                }}
              />
              {!selectedCustomer && query && (
                <div className="suggestions">
                  {suggestions.map((customer) => (
                    <button
                      type="button"
                      key={customer.id}
                      onClick={() => {
                        setSelectedCustomer(customer);
                        setQuery("");
                      }}
                    >
                      {customer.name} <span>{customer.email}</span>
                    </button>
                  ))}
                </div>
              )}
            </label>
          )}
          <div className="review-grid">
            <div>
              <span>Customer</span>
              <strong>{selectedCustomer ? selectedCustomer.name : "Select customer"}</strong>
            </div>
            <div>
              <span>Plan</span>
              <strong>{plan.name}</strong>
            </div>
            <div>
              <span>Billing</span>
              <strong>{plan.billingCycle}</strong>
            </div>
            <div>
              <span>Total</span>
              <strong>BDT {withTax(plan)}</strong>
            </div>
          </div>
          <button type="submit" disabled={!selectedCustomer}>Buy Subscription</button>
        </form>
      </section>
    </div>
  );
}

function ConfirmationModal({ title, message, confirmLabel, onCancel, onConfirm }) {
  const [busy, setBusy] = useState(false);

  async function submit(event) {
    event.preventDefault();
    setBusy(true);
    try {
      await onConfirm();
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="modal-backdrop" role="dialog" aria-modal="true">
      <section className="modal confirm-modal">
        <div className="panel-header">
          <h3>{title}</h3>
          <button className="secondary" onClick={onCancel} disabled={busy}>Close</button>
        </div>
        <form className="stack" onSubmit={submit}>
          <p className="confirm-message">{message}</p>
          <div className="confirm-actions">
            <button type="button" className="secondary" onClick={onCancel} disabled={busy}>Cancel</button>
            <button type="submit" className="danger" disabled={busy}>{busy ? "Deleting..." : confirmLabel}</button>
          </div>
        </form>
      </section>
    </div>
  );
}

function FinancePanel() {
  const [section, setSection] = useState("subscriptions");
  const [invoices, setInvoices] = useState([]);
  const [payments, setPayments] = useState([]);
  const [subscriptions, setSubscriptions] = useState([]);

  const load = () => {
    api.invoices().then(setInvoices);
    api.payments().then(setPayments);
    api.subscriptions().then(setSubscriptions);
  };

  useEffect(load, []);

  return (
    <div className="stack">
      <Header title="Finance Operations" subtitle="Monitor invoices, payments, refunds, and recurring billing." />
      <div className="toolbar">
        <button onClick={async () => { await api.recurringBilling(); load(); }}>Run Recurring Billing</button>
        <button className="secondary" onClick={() => exportJson({ invoices, payments })}>Export JSON</button>
      </div>
      <WorkTabs
        tabs={[
          { id: "subscriptions", label: "Subscriptions", count: subscriptions.length },
          { id: "invoices", label: "Invoices", count: invoices.length },
          { id: "payments", label: "Payments", count: payments.length },
        ]}
        active={section}
        onChange={setSection}
      />
      {section === "subscriptions" && (
        <ActionTable
          title="Active Internet Subscriptions"
          rows={subscriptions}
          columns={["id", "user", "plan", "status", "startDate"]}
          renderExtra={(row) => row.status === "ACTIVE" && <button onClick={async () => { await api.generateInvoice(row.id); load(); }}>Generate Invoice</button>}
        />
      )}
      {section === "invoices" && (
        <ActionTable
          title="Invoices"
          rows={invoices}
          columns={["id", "subscription", "amount", "dueDate", "status"]}
          renderExtra={(row) => row.status !== "PAID" && (
            <button onClick={async () => { await api.sendReminder(row.id); load(); }}>Send Reminder</button>
          )}
        />
      )}
      {section === "payments" && (
        <ActionTable
          title="Payments"
          rows={payments}
          columns={["id", "transactionId", "amount", "paymentStatus", "paymentDate"]}
          renderExtra={(row) => row.paymentStatus === "SUCCESS" && <button onClick={async () => { await api.refund(row.id); load(); }}>Refund</button>}
        />
      )}
    </div>
  );
}

function WorkTabs({ tabs, active, onChange, variant = "secondary" }) {
  return (
    <nav className={`work-tabs ${variant}`} aria-label="Management sections">
      {tabs.map((tab) => (
        <button
          type="button"
          key={tab.id}
          className={active === tab.id ? "active" : ""}
          onClick={() => onChange(tab.id)}
        >
          <span>{tab.label}</span>
          {typeof tab.count === "number" && <strong>{tab.count}</strong>}
        </button>
      ))}
    </nav>
  );
}

function Header({ title, subtitle }) {
  return (
    <header>
      <h1>{title}</h1>
      <p className="muted">{subtitle}</p>
    </header>
  );
}

function Metric({ label, value }) {
  return (
    <article className="metric">
      <span>{label}</span>
      <strong>{value}</strong>
    </article>
  );
}

function Table({ title, rows, columns }) {
  return <ActionTable title={title} rows={rows} columns={columns} />;
}

function ActionTable({ title, rows, columns, renderExtra }) {
  return (
    <section className="panel">
      <div className="panel-header">
        <h3>{title}</h3>
        <span>{rows.length} records</span>
      </div>
      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              {columns.map((column) => <th key={column}>{column}</th>)}
              {renderExtra && <th>actions</th>}
            </tr>
          </thead>
          <tbody>
            {rows.map((row, index) => (
              <tr key={row.id || index}>
                {columns.map((column) => <td key={column}>{formatValue(row[column])}</td>)}
                {renderExtra && <td>{renderExtra(row)}</td>}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}

function formatValue(value) {
  if (value === null || value === undefined) return "-";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  if (typeof value === "object") return value.email || value.name || value.id || "-";
  return String(value);
}

function withTax(plan) {
  const price = Number(plan.price || 0);
  const tax = Number(plan.taxRate || 0);
  return (price + (price * tax) / 100).toFixed(2);
}

function exportJson(data) {
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: "application/json" });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download = "sbms-finance-export.json";
  anchor.click();
  URL.revokeObjectURL(url);
}

createRoot(document.getElementById("root")).render(<App />);
