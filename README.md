# CareCircle

CareCircle is a mobile-first medicine reminder app concept for personal use and optional family care. It is being built with Flutter, with a local-first MVP and a later path to secure caregiver sharing and backup.

The app is intended for reminders and record keeping. It does not diagnose conditions, prescribe medicines, or recommend changes to a medication schedule.

## Current prototype

The current app includes:

- A CareCircle app shell with Today, Medicines, History, and Settings navigation.
- Local profiles, including adding and switching between profiles.
- A Medicines screen to add and edit medicine names, optional notes, and daily reminder times.
- A Today screen that reads schedules from local SQLite storage.
- Taken and Skipped actions saved as local dose events.

Profiles, medicines, schedules, and dose events persist on the device. The History and Settings tabs are still placeholders. Local notifications, sign-in, cloud backup, and cross-device family sharing have not been implemented. SQLite is currently configured for Android and iOS; running the app on web or desktop needs a platform-specific database adapter.

## Run locally

Requirements: Flutter SDK compatible with the project’s Dart `3.7.2` constraint, and an Android or iOS development environment.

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

1. Add real local notifications and notification permission handling.
2. Build a dedicated dose history screen and schedule editing actions such as pause/archive.
3. Improve profile and data management, including deletion and export.
4. Explore optional encrypted cloud backup and secure caregiver sharing in later phases.

The MVP does not require sign-up. Separate-device caregiver access will require a backend and account-based permissions.
