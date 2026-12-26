# Week 10 — Campus Event Pro

This folder contains the complete Week 10 mini project. It is the existing
CampusEvent Finance application upgraded into a single Flutter client with a
Spring backend.

## Included

- Responsive Campus Event Pro dashboard
- Student, event, registration, payment, expense, and report workflows
- Financial analytics and transaction management
- Notifications and app-level simulated messages
- Editable, persistent multi-source RSS management
- Email draft handoff
- Browser/Android GPS location
- Secure JWT login and administrator signup

## Run

```powershell
flutter pub get
flutter test
flutter analyze
flutter run -d chrome
```

The Spring backend is in `backend/`. Start it with the documented database
and JWT environment variables before testing secure login/signup.

See `docs/WEEK_10/REPORT.md` for actual testing results and limitations.
