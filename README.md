# Subscription and Billing Management System

SBMS is a full-stack Subscription and Billing Management System for an internet service provider workflow. It includes role-based portals for admins, customers, and finance officers, with subscription plan management, billing, payments, notifications, audit logs, and dashboard reporting.

This project is built as a lab/final project and is targeted for local development on Windows.

## Features

- Role-based login for Admin, Customer, and Finance Officer
- Admin dashboard with summary statistics and audit logs
- User management for customers and finance officers
- Subscription plan creation and deactivation
- Customer plan browsing and subscription purchase flow
- Subscription actions: activate, pause, resume, cancel, and upgrade
- Invoice generation and payment simulation
- Payment monitoring and refund simulation
- Recurring billing trigger
- Customer notifications
- JSON export for finance records
- Responsive React frontend with tabbed management screens

## Tech Stack

### Backend

- Java
- Spring Boot
- Spring Web
- Spring Data JPA
- Maven

### Frontend

- React
- Vite
- CSS

### Database

- MySQL
- XAMPP recommended for local Windows setup

## Project Structure

```text
sbms/
|-- backend/              # Spring Boot backend
|   |-- src/
|   |-- pom.xml
|   |-- backend.log
|   `-- backend.err.log
|-- frontend/             # React + Vite frontend
|   |-- src/
|   |-- package.json
|   |-- frontend.log
|   `-- frontend.err.log
|-- database/             # Database schema files
|-- sbmsDOC/              # Project documents
|-- run.bat               # Windows startup wrapper
|-- shutdown.bat          # Windows shutdown wrapper
|-- run.ps1               # PowerShell startup script
|-- shutdown.ps1          # PowerShell shutdown script
|-- run.sh                # Git Bash startup script
|-- shutdown.sh           # Git Bash shutdown script
`-- README.md
```

## Prerequisites

Install the following before running the project:

- Java JDK
- Maven
- Node.js and npm
- XAMPP with MySQL
- PowerShell or Command Prompt

Check installations:

```powershell
java -version
mvn -version
node -v
npm -v
```

## Database Setup

1. Start XAMPP.
2. Start MySQL.
3. Open phpMyAdmin.
4. Create a database named:

```text
sbms_db
```

Alternatively, run the SQL file from:

```text
database/schema.sql
```

Default backend database configuration:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/sbms_db?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=root
spring.datasource.password=
```

If your MySQL root user has a password, update:

```text
backend/src/main/resources/application.properties
```

## Quick Start on Windows

From the project root, run:

```powershell
.\run.bat
```

This script starts:

- React frontend
- Spring Boot backend

The script also installs frontend dependencies if `frontend/node_modules` is missing.

To stop both services:

```powershell
.\shutdown.bat
```

You can also run the PowerShell scripts directly:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1
powershell -ExecutionPolicy Bypass -File .\shutdown.ps1
```

## Manual Run

### Run Backend

```powershell
cd backend
mvn spring-boot:run
```

Backend URL:

```text
http://localhost:8080
```

### Run Frontend

PowerShell may block `npm.ps1`, so use `npm.cmd` on Windows:

```powershell
cd frontend
npm.cmd install
npm.cmd run dev
```

Frontend URL:

```text
http://localhost:5173
```

If port `5173` is already in use, Vite may automatically use another port such as `5174`.

## Demo Accounts

The backend seeds demo users and sample plans when it starts.

```text
Admin
Email: admin@sbms.local
Password: admin123

Customer
Email: customer@sbms.local
Password: customer123

Finance Officer
Email: finance@sbms.local
Password: finance123
```

## Main Workflows

### Admin

- View dashboard stats
- View audit logs
- Create users
- Create subscription plans
- Delete/deactivate available plans
- Monitor subscriptions
- Monitor invoices and payments

### Customer

- Browse plans
- Buy subscriptions
- View subscription history
- Upgrade, pause, resume, or cancel subscriptions
- View and pay invoices
- View notifications

### Finance Officer

- Monitor subscriptions
- Generate invoices
- Send payment reminders
- Monitor payments
- Process refunds
- Run recurring billing
- Export finance data as JSON

## Logs

Runtime logs are written to:

```text
frontend/frontend.log
frontend/frontend.err.log
backend/backend.log
backend/backend.err.log
```

The startup scripts store process IDs in:

```text
.runtime/
```

## API Base URL

The frontend currently calls the backend at:

```text
http://localhost:8080/api
```

This is configured in:

```text
frontend/src/api.js
```

## Build Frontend

```powershell
cd frontend
npm.cmd run build
```

The production build is generated in:

```text
frontend/dist
```

## Important Notes

- Authentication is simplified for lab/demo use.
- Passwords are stored and compared in a simplified way.
- Payment processing is simulated.
- Notifications are stored in the application database instead of being sent by email/SMS.
- Plan deletion is implemented as deactivation so existing subscription history remains valid.

For a production version, add Spring Security, BCrypt password hashing, JWT or session-based authentication, real payment integration, email/SMS providers, stronger validation, and proper access-control enforcement.

## License

This project is intended for academic/lab use. Add a license file before publishing if you want to define reuse permissions.
