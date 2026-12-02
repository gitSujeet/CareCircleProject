# CareCircle — Architecture Design

## 1. Purpose

This document describes the proposed technical architecture for CareCircle, a Flutter mobile app for personal medication reminders and optional family caregiver coordination. It is a design for the portfolio MVP and a path to a later backend; it does not claim that these components already exist in the codebase.

## 2. Architecture goals

- Make personal reminders useful without requiring an account or network connection.
- Keep medicine schedules and dose history private by default.
- Support a clear path from one-device local storage to account-based family sharing.
- Keep reminder scheduling separate from screen code so it can be tested and changed independently.
- Avoid medical advice: the app records user-entered schedules and dose events only.
- Keep the first release small enough to build and demonstrate as a portfolio project.

## 3. High-level architecture

Use a **feature-first Flutter app with lightweight layers**. The MVP is a single mobile app process with local persistence and operating-system notifications. A backend is introduced later behind the same repository interfaces.

```mermaid
flowchart TB
  subgraph App[Flutter mobile app]
    UI[Presentation: screens and widgets]
    State[Application: controllers and use cases]
    Domain[Domain: entities, rules, repository contracts]
    Data[Data: local repositories and storage mapping]
    Notify[Platform adapters: local notifications]
    UI --> State --> Domain
    Data --> Domain
    State --> Data
    State --> Notify
  end
  Local[(Local database)] <--> Data
  OS[Android / iOS notification scheduler] <--> Notify
  Data -. Later: sync implementation .-> API[Backend API]
  API --> DB[(Cloud database)]
  API --> Push[Push notification service]
```

### Layer responsibilities

- **Presentation:** Renders the home schedule, medicine editor, dose history, and sharing settings. It should not contain database or notification scheduling logic.
- **Application:** Coordinates actions such as adding a medicine, recording a dose, and rebuilding reminders after a schedule changes. Use Riverpod providers and Notifiers for feature state and dependency injection; keep business rules in feature/application or domain code rather than widgets.
- **Domain:** Defines core models, repository contracts, and rules that do not depend on Flutter widgets or a specific database.
- **Data:** Implements repositories using local storage in the MVP. Later, it can coordinate local cache and remote sync without changing screens.
- **Platform adapters:** Wrap local notifications, permission checks, and any future OS integrations behind app-owned interfaces.

## 4. Suggested project structure

```text
lib/
  main.dart
  app/
    care_circle_app.dart
    care_circle_shell.dart
    theme/
      app_theme.dart
  features/
    schedule/
      application/
        today_controller.dart
      data/
        sample_schedule_repository.dart
      domain/
        dose_item.dart
        schedule_repository.dart
      presentation/
        today_screen.dart
    medicines/
      presentation/
      application/
      domain/
      data/
    dose_history/
      presentation/
      application/
      domain/
      data/
    profiles/
      presentation/
      application/
      domain/
      data/
    sharing/              # later phase
```

Keep features cohesive. A feature can omit a layer when it adds no value; the structure is a guide, not a requirement to create empty folders. Create `core/` only when a service or utility is genuinely shared by multiple features. The `application/` layer contains use-case coordination and Riverpod controllers; add separate use-case classes only when the logic grows or is reused.

## 5. Core data model

The MVP should model a dose as an event rather than a mutable checkbox. This gives a useful history and supports multiple caregivers recording actions later.

### `CareProfile`

- `id`
- `displayName`
- `createdAt`
- `sharingEnabled` (false by default)

### `Medicine`

- `id`, `profileId`
- `displayName`
- `instructions` (optional free text entered by the user; never generated as medical advice)
- `startDate`, `endDate` (optional)
- `isActive`
- `createdAt`, `updatedAt`

Avoid storing diagnosis or other clinical details unless a validated product need requires them.

### `DoseSchedule`

- `id`, `medicineId`
- `frequencyType` (MVP may start with selected times per day)
- `localTimes` (one or more wall-clock times)
- `daysOfWeek` (optional)
- `startDate`, `endDate` (optional)
- `timeZoneId`
- `isEnabled`

Represent a recurring schedule as local wall-clock intent plus a time-zone identifier. Do not model “every day at 8:00” as a fixed UTC timestamp; that would shift the reminder when time zones or daylight-saving rules change.

### `DoseEvent`

- `id`, `profileId`, `medicineId`, `scheduleId`
- `scheduledFor` (the intended occurrence)
- `status`: `taken`, `skipped`, or `missed`
- `recordedAt`
- `recordedById` (local user in MVP; authenticated actor later)
- `note` (optional)

Use a stable occurrence key derived from schedule ID and scheduled time to prevent duplicate actions for the same occurrence. Treat corrections as an update with an audit trail in the shared phase.

### `Supply` (optional MVP feature)

- `medicineId`
- `quantityRemaining` (optional)
- `lowSupplyThreshold` (optional)
- `unitLabel` (optional)

Supply counts are user-maintained estimates, not verified inventory.

### `CaregiverMembership` (later phase)

- `profileId`, `userId`
- `role`: `owner`, `caregiver` (add finer permissions only when needed)
- `permissions`
- `invitedAt`, `acceptedAt`, `revokedAt`

Sharing must be explicit, visible to the profile owner, and revocable.

## 6. MVP data flow

### Creating or changing a schedule

1. The user edits a medicine and its reminder times.
2. The application layer validates required fields and date/time ranges; it does not evaluate whether a medication instruction is clinically correct.
3. The repository saves the medicine and schedule locally.
4. The reminder service cancels obsolete notification IDs and schedules upcoming occurrences with the operating system.
5. The UI reflects the saved state and any notification permission limitations.

### Recording a dose

1. A user taps `Taken` or `Skipped` from the reminder or schedule screen.
2. The application layer creates or updates the event for that scheduled occurrence.
3. The repository persists the event locally.
4. Related screens refresh from repository state. In the family phase, the event is queued for sync and attributed to the authenticated caregiver.

### Missed doses

The app may derive a `missed` state when a scheduled window has passed and no event exists, but must clearly distinguish this derived state from a user-confirmed action. It must not tell the user to take an extra dose or change the schedule. Notification copy should direct users to their clinician's or prescription's instructions.

## 7. Local notifications

- Schedule reminders on the device for personal mode; do not require push notification infrastructure for the MVP.
- Ask for notification permission when the user sets up their first reminder, with a clear explanation and recovery path if permission is denied.
- Keep notification payloads minimal. Offer a privacy setting to hide medicine names on the lock screen.
- Use deterministic notification identifiers so edits, pauses, deletions, and rescheduling can cancel the correct reminders.
- Reconcile scheduled notifications at app launch and after schedule edits, time-zone changes, or relevant OS reboot events where platform support requires it.
- Account for platform limits on pending notifications by scheduling a rolling window and replenishing it when the app opens or a notification fires.
- Use an injectable clock and reminder scheduler interface to make scheduling behavior testable.
- Local notifications are best-effort OS behavior; communicate that users should not use the app as their only safety mechanism for critical treatment.

## 8. Local persistence and offline behavior

- Use a local database behind repository interfaces; do not let widgets access the database directly.
- Persist profile, medicine, schedule, and dose-event records so the app works without internet.
- Add schema versioning and migrations from the first persistent-storage release.
- Evaluate encrypted storage because medication schedules are sensitive personal data. Keep encryption keys in platform-secure storage where supported; do not store keys beside the encrypted database.
- Do not claim end-to-end encryption unless the full design and implementation provide it.
- Provide a clear data export and delete-account/data path before cloud sync is released.

### Optional Google Drive backup

CareCircle can add an opt-in backup to the user's Google Drive while keeping the local database as the app's working copy. This is technically possible through the Google Drive API, but it is a separate cloud-copy feature, not a replacement for local persistence or the same private backup mechanism used internally by WhatsApp.

Two Drive approaches are available:

| Approach | User experience | Access model | Best fit |
| --- | --- | --- | --- |
| App data folder (`appDataFolder`) | Hidden, app-managed backup; user does not browse the file in Drive | The app accesses its own hidden app data using the `drive.appdata` scope | Automatic backup and restore with minimal Drive access |
| User-visible backup file | A named backup file/folder the user can see and manage in Drive | Use narrowly scoped access such as `drive.file`; let the user choose or authorize the file | Manual “Back up to Drive” / “Restore from Drive” controls |

Google documents the hidden app data folder as private to the app and inaccessible in the normal Drive UI. It is suitable for app-controlled backup, but the user should be offered in-app backup status, last-backup time, restore, and deletion controls. A user-visible file gives the user more direct control but requires a file-selection experience and careful handling of conflicts. Do not request broad access to all Drive files when a narrower scope is sufficient.

Backup requirements:

- Make Drive backup explicitly opt-in and explain that it stores sensitive medication information in the user's Google account.
- Encrypt the backup on the device before upload. For a portable, user-visible backup, consider a user-held passphrase; for app-managed backup, use a carefully designed key-recovery flow. Never upload a plaintext database or store the encryption key beside the backup.
- Include a format version, creation time, app version, and integrity check so restore can detect incompatible or damaged files.
- Use atomic restore: validate and decrypt first, show which local data will be replaced or merged, then apply the restore.
- Handle revoked Google authorization, offline state, quota errors, duplicate backup files, and failed uploads without deleting the only valid local copy.
- Provide “Back up now,” last successful backup time, “Restore,” and “Delete backup” actions. Never silently replace a newer backup with older local data.
- Treat Drive backup and backend family sync as separate capabilities. A private backup does not make records available to invited caregivers or synchronize dose events between devices in real time.
- Keep a platform-neutral backup interface so an iCloud or other supported provider could be considered later; do not imply Google Drive is configured on iOS automatically.

For the portfolio MVP, implement local persistence first. A later backup phase can begin with encrypted export/import, then add Google Drive authorization and upload after the backup/restore format and recovery experience have been designed.

## 9. Backend and synchronization phase

The first backend should be a small authenticated API, not a collection of unrelated services. It can own account identity, profile membership, sharing permissions, and synchronized records.

```text
Mobile app
  ├─ Local database (cache and offline writes)
  ├─ Repository interface
  └─ Sync coordinator
        └─ HTTPS API
             ├─ Authentication and authorization
             ├─ Profiles and caregiver membership
             ├─ Medicines and schedules
             ├─ Dose event history
             └─ Push notification dispatch
```

Sync design principles:

- The local database remains the app's immediate read source for responsive screens.
- Give every record a stable ID and track `updatedAt` plus a server version or equivalent sync cursor.
- Queue offline writes and retry safely; API operations should be idempotent.
- Dose actions should be append-oriented events. If two caregivers act on the same dose, preserve both action history and resolve the visible status with an explicit, reviewable rule rather than silently discarding one.
- Enforce profile membership and role permissions on the server for every read and write. Hiding UI controls is not authorization.
- Revoke access promptly and ensure revoked caregivers cannot fetch future data.
- Do not send medicine names in push notification text by default; use generic lock-screen copy and fetch details only after app unlock where practical.
- Back up data securely and document retention, deletion, and recovery behavior.

## 10. Security and privacy requirements

- No public medicine profiles or discoverable care circles.
- Sharing is opt-in and scoped to an individual profile.
- Use secure transport (HTTPS) for all backend communication.
- Store authentication credentials in OS-secure storage.
- Minimize logs; never log medicine names, notes, or notification payload details in production diagnostics.
- Restrict analytics to minimal, non-sensitive product events and obtain appropriate consent.
- Provide local app lock as a later option if user research supports it.
- Threat model account takeover, a lost/unlocked phone, caregiver misuse, accidental sharing, and stale invitations before launch of family sync.

## 11. Reliability and edge cases

- App process killed or device restarted.
- Notification permission denied or later revoked.
- Device time, time zone, or daylight-saving rules change.
- Schedule edited close to an upcoming reminder.
- Duplicate notification tap or repeated dose action.
- Several caregivers record a dose around the same time.
- Medicine paused, ended, or deleted while reminders are queued.
- Local storage migration fails or device storage is full.
- A user changes phones or loses access to an account in the backend phase.

For each, define a visible recovery path; do not silently report a reminder as guaranteed.

## 12. Deployment phases

### Phase 1 — Portfolio MVP

- Personal mode, one local device, local database, local notifications, medicine editor, dose status, simple history, and supply reminder.
- Use sample content only for demo profiles and clearly label it.
- No accounts, cloud sync, caregiver invites, medical integrations, or automatic medication advice.

### Phase 2 — Private family sharing

- Authentication, encrypted transport and storage, profile ownership, caregiver invitations, permission management, audit events, sync, and push notification preferences.
- Run a privacy and security review before inviting real users.

### Phase 3 — Validated integrations and paid plan

- Evaluate backup, multi-profile, and caregiver plan value with users.
- Add integrations only with clear user benefit, partner availability, and appropriate consent.
- Keep essential reminders usable without a subscription; test willingness to pay rather than assuming it.

## 13. Architecture decisions to confirm during implementation

| Decision | Current direction | Revisit when |
| --- | --- | --- |
| State management | `flutter_riverpod`; use providers for dependencies/read-only state and Notifiers for feature actions/state | Revisit only if team conventions or app complexity make another approach materially better |
| Local database | `sqflite` + `path` behind repositories for Android/iOS; database schema version 1 | If desktop or web support becomes a target, add a platform-specific database adapter |
| Local notifications | Use a maintained plugin with Android/iOS support | Before implementing reminder scheduling |
| Authentication | None in Phase 1 | Before family sharing |
| Cloud backup | Not in Phase 1; later opt-in encrypted Drive backup is feasible | After local data model and restore flow stabilize |
| Backend | Single API with relational data model is a reasonable starting point | After the MVP validates shared-care demand |
| Analytics | Minimal and non-sensitive | Before any production telemetry |

## 14. Current codebase status

The app has an `app/` shell and theme, SQLite persistence, and layered `profiles`, `medicines`, and `schedule` features. Profiles, medicine details, daily schedule times, and taken/skipped dose events are stored locally. Today loads its schedule from SQLite. Sign-in, real notification scheduling, a dedicated History screen, encrypted local storage, cloud backup, and backend sync are not implemented yet. The current SQLite implementation targets Android/iOS; other platforms need a database adapter.

## Related document

- [CareCircle Project Brief](FAMILY_MEDICINE_REMINDER_PROJECT_BRIEF.md)
