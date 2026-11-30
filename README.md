# CareCircle

CareCircle is a mobile-first medicine reminder app concept for personal use and optional family care. It is being built with Flutter, with a local-first MVP and a later path to secure caregiver sharing and backup.

The app is intended for reminders and record keeping. It does not diagnose conditions, prescribe medicines, or recommend changes to a medication schedule.

## Current prototype

The current app includes:

- A CareCircle app shell with Today, Medicines, History, and Settings navigation.
- A Today screen showing sample reminders and progress for the day.
- Interactive sample actions to mark an item as Taken or Skipped.
- A demo profile selector.

The current reminders and profiles are sample data held in memory. They reset when the app restarts. Local persistence, medicine management, real notifications, and cross-device family sharing have not been implemented yet. The Medicines, History, and Settings tabs are placeholders.

## Run locally

Requirements: Flutter SDK with Dart `3.7.2` or later compatible with the project constraint, and an Android or iOS development environment.

```bash
flutter pub get
flutter run
```

Riverpod is used for app state management. See `pubspec.yaml` for the current dependency versions.

## Project documentation

- [Project brief](docs/FAMILY_MEDICINE_REMINDER_PROJECT_BRIEF.md) — product goal, users, safety, privacy, and possible revenue model.
- [MVP design](docs/MVP_DESIGN.md) — scope, screens, navigation, user flows, and acceptance criteria.
- [Architecture design](docs/ARCHITECTURE_DESIGN.md) — Flutter layers, data model, local reminders, privacy, and future sync/backup.

## Planned MVP direction

1. Build medicine creation and editing flows.
2. Add local persistence so schedules survive app restarts.
3. Add local notifications and dose history.
4. Support multiple profiles on one device.
5. Explore optional encrypted cloud backup and secure caregiver sharing in later phases.

The MVP does not require sign-up. Separate-device caregiver access will require a backend and account-based permissions.
