# Event Management System

A Flutter mobile application built with Clean Architecture, BLoC state management, and go_router navigation.

## Test Credentials

| Role  | Username | Password |
|-------|----------|----------|
| Admin | admin    | admin123 |
| User  | user     | user123  |

## Features

**Authentication**
- Secure login with password masking
- Role-based access control (Admin / User)
- Persistent session using SharedPreferences
- Auto-login on app restart

**Maintenance Module (Admin only)**
- Add Membership — all fields mandatory, UUID auto-generation, expiry calculation
- Update Membership — search by number, extend or cancel membership
- Radio buttons for duration selection (6 months / 1 year / 2 years)
- Checkbox confirmation before submission

**Reports Module (Admin + User)**
- View all memberships with status filters (All / Active / Inactive / Expired)
- Summary cards showing total, active, inactive, expired counts
- Pull-to-refresh support

**Transactions Module (Admin + User)**
- Record payments, refunds, and adjustments against memberships
- Filter transactions by type and search by member name/number
- Running total of payments collected
- Persistent storage via SharedPreferences
- Share member details via share_plus

## Architecture

This app follows **Clean Architecture** with three distinct layers:

- **Presentation** — Flutter widgets, BLoC (events/states/bloc), screen files
- **Domain** — Entities, abstract repository interfaces, use cases
- **Data** — Repository implementations, models, SharedPreferences persistence

Each feature (`auth`, `maintenance`, `transactions`, `reports`) is self-contained with its own presentation/domain/data layers. Dependency injection is handled by `get_it`, keeping layers fully decoupled.

## Tech Stack

| Technology | Usage |
|------------|-------|
| Flutter | UI framework |
| flutter_bloc 8.1.3 | State management |
| go_router 13.0.0 | Navigation + deep linking |
| shared_preferences | Session + data persistence |
| equatable | Value equality for BLoC states |
| uuid | Auto membership number generation |
| get_it | Dependency injection |
| share_plus | Share member details externally |

## Requirements Implemented

- [x] Flow follows application flowchart
- [x] Maintenance module built first (required for Reports + Transactions)
- [x] Radio buttons — only one selectable at a time
- [x] Checkbox — checked implies yes, unchecked implies no
- [x] Passwords hidden on login screen
- [x] Admin access — Maintenance, Reports, Transactions
- [x] User access — Reports and Transactions only
- [x] Form validations on all screens
- [x] Session management with persistent login
- [x] Maintenance menu visible to Admin only
- [x] Chart navigation link on all screens
- [x] Transaction persistence across sessions (SharedPreferences)
- [x] Share member details via share_plus

## Setup Instructions

```bash
# Clone the repository
git clone https://github.com/tejaswinisingh/event_management_system.git

# Navigate to project
cd event_management_system

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Design System

| Token | Value |
|-------|-------|
| Background | #0D0D1A |
| Surface | #1A1040 |
| Gold Accent | #D4AF37 |
| Text Primary | #F0EEF8 |
| Success | #4CAF50 |
| Error | #FF6B6B |
