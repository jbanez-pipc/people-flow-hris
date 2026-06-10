# PeopleFlow HRIS

A mobile HR Information System for Philippine companies — attendance, leave
filing, payslips, onboarding and the employee 201 file, all in one app.

This Flutter project implements the **PeopleFlow** mobile prototype (React/HTML
design reference, "PeopleFlow — HRIS Prototype").

## Screens

- **Splash** — logo, tagline, "Get Started" CTA
- **Login (OTP)** — PH mobile number + 6-digit SMS code
- **Home** — greeting, live attendance card, quick actions, leave balance,
  today's schedule
- **Clock In / Out** — live clock, geofenced location, selfie or office QR
  verification
- **Leave** — file a leave request (type picker, Airbnb-style range calendar,
  reason) and leave history (infinite scroll)
- **Notifications** — unread badges, mark-all-read, infinite scroll
- **Payslips** — semi-monthly payslip list (infinite scroll)
- **Attendance / DTR** — monthly calendar with status dots + daily logs
- **My 201 File** — profile header, Personal / Employment / Statutory info,
  Document Vault, Audit Trail
- **Onboarding** — progress ring + document checklist
- **Document Upload** — category tabs, file picker preview, upload flow

## Design system

| Token | Value |
| --- | --- |
| Primary (orange) | `#FF5A1F` (gradient with `#FF7A47`) |
| Secondary (blue) | `#0057FF` |
| Ink (text) | `#222222` / `#4A4A4A` / `#717171` / `#9A9A9A` |
| Background | `#FFFFFF` / `#F7F7F7`, line `#EBEBEB` |
| Status colors | green `#1B9E5A`, yellow `#E0A100`, red `#E03131` |
| Font | Plus Jakarta Sans (400–800) |
| Radius | sm 10, md 14, lg 16, xl 22, pill 999 |
| Shadows | soft card shadow + orange glow on primary actions |

### Navigation

Bottom tab bar with 5 destinations: **Home, Leave, Clock (raised center FAB),
201 File, Profile**. Sub-screens (Notifications, Payslips, DTR, Onboarding,
Upload, Leave History) push over the tab content with a back button in the
app header.

### Shared components

- `Button` (primary / secondary / outline / ghost / dark, with loading state)
- `Card`, `Badge`, `Avatar`, `SectionHeader`
- `AppHeader` (back button, title, subtitle, trailing action)
- `TabBar` with raised center action
- Pull-to-refresh + infinite scroll list (`ScrollView`)
- Skeleton loaders, empty states, full-page loader
- Modal dialog system (success / error / info / confirm)
- Custom rounded stroke icon set (~30 icons)

### Mock data

PH-context sample data for one employee (Belle Santos, Product Designer),
leave balances/history, payslips, DTR records, onboarding documents, document
vault, and an audit trail.

## Getting started

```bash
flutter pub get
flutter run
```

## Status

🚧 Initial scaffold — design system, navigation and screens are being ported
from the design reference.
