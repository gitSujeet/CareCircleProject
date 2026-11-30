# CareCircle — MVP Product Design

## 1. Purpose

This document defines the first usable CareCircle mobile release: the user problem it addresses, included features, navigation, key screens, and completion criteria. It complements the [Project Brief](FAMILY_MEDICINE_REMINDER_PROJECT_BRIEF.md) and [Architecture Design](ARCHITECTURE_DESIGN.md).

## 2. MVP goal

Help one person reliably organize their own medicine reminders, with the option to manage more than one family profile on the same phone. Users can see what is due, record what happened, and review recent history.

The first MVP is **local-first on one device**. It does not yet provide caregiver access from separate phones. That requires accounts, secure sharing, and backend synchronization, which belong in a later phase.

## 3. Target user and primary job

**Primary user:** A person who wants reminders for their own medicines, or a family member who helps maintain reminders for someone in their household.

**Primary job:** “Help me see what is due today and record whether each scheduled dose was taken or skipped.”

The first release is a reminder and record-keeping tool. Users enter schedules based on their own prescription or clinician instructions. The app does not tell users what medicine to take or how to change a schedule.

## 4. MVP scope

### Included

- Android and iOS Flutter app.
- First-run explanation and notification permission flow.
- A default personal profile, with optional additional profiles on the same device.
- Add, edit, pause, and archive a medicine.
- Schedule one or more reminder times on selected days.
- Local notifications for scheduled reminders.
- Today view grouped by time/status.
- Record `Taken` or `Skipped`; show an unrecorded past occurrence as `Missed` with clear wording that it is inferred.
- Recent dose history by profile.
- Optional medicine supply amount and low-supply threshold.
- Local persistence and usable core screens without network access.
- Privacy controls for reminder text on the lock screen.

### Explicitly deferred

- User accounts, caregiver invitations, and multi-device live sharing.
- Cloud backend and Google Drive backup/restore.
- Pharmacy ordering, payment, prescription scanning, and health-platform integrations.
- Dose recommendations, diagnosis, interaction checks, or generated medical advice.
- Public profiles, social features, and advertising.
- Complex tapering, variable/as-needed dosing, or clinical regimen authoring in the first release.

## 5. Navigation

Use a small bottom navigation bar:

| Tab | Purpose |
| --- | --- |
| Today | See upcoming, due, and completed reminders for the selected profile |
| Medicines | Browse active medicines and add or edit them |
| History | Review recent taken, skipped, and inferred missed events |
| Settings | Manage profiles, notification privacy, and app preferences |

The selected care profile is visible in the app bar on Today, Medicines, and History. Tapping the profile control opens a profile switcher and an “Add profile” action. Every screen must make clear which profile is being viewed or edited.

## 6. Key screens

### 6.1 Welcome and setup

Explain the app in plain language: reminders and record keeping, not medical advice. Offer:

- `Set up my reminders`
- `Set up a family profile` (can also be done later)

Do not require account creation. Ask for notification permission when the user creates their first reminder, after explaining why it is needed.

### 6.2 Today

The home screen answers “What is next?” and “What have I recorded today?”

- Profile name and date.
- Next scheduled reminder highlighted.
- Chronological list of today's occurrences.
- Status chips: `Upcoming`, `Due`, `Taken`, `Skipped`, or `Missed`.
- `Taken` and `Skipped` actions for due occurrences.
- Empty state with a clear `Add a medicine` action.
- If notification permission is disabled, show a non-blocking banner with a route to settings.

Do not imply a reminder was delivered or a dose was taken merely because an occurrence appears on screen.

### 6.3 Add or edit medicine

Use a short, stepwise form or a single scrollable form with clear sections:

1. **Medicine details:** Name (required); optional amount/instructions as entered by the user.
2. **Reminder schedule:** Selected days and one or more local times.
3. **Dates:** Start date; optional end date.
4. **Supply (optional):** Current quantity and low-supply threshold.
5. **Review:** Summarize the schedule and remind the user to follow their prescription or clinician's instructions.

Do not infer a dose from a medicine name, suggest a frequency, or auto-correct a clinical instruction. Save is disabled until required fields and at least one valid reminder time are present.

### 6.4 Medicines list

- Active medicines grouped by profile.
- Name, next reminder, and active/paused state.
- Add action.
- Medicine detail/edit view with pause and archive actions.
- Confirmation before archiving a medicine that has future reminders.

### 6.5 Dose action

When a user marks an occurrence:

- Save `Taken` or `Skipped` with local timestamp and profile.
- Show a brief confirmation and update Today and History.
- Permit correction from History; preserve enough event metadata to avoid silently changing the audit history in a future shared version.
- Do not show a directive about taking a missed dose.

### 6.6 History

- Recent events grouped by day.
- Filter by profile and optionally by medicine.
- Clearly label user-recorded status versus inferred missed occurrence.
- Empty state explains that events appear after reminders are recorded.

### 6.7 Profiles and settings

- Add, rename, and select profiles stored on this device.
- Explain that profiles are local to this phone and are not shared with other devices in the MVP.
- Choose whether lock-screen notifications show medicine names or generic reminder text.
- Notification permission status and help link to OS settings.
- Data and privacy information; local data deletion action with confirmation.

## 7. Core user flows

### Flow A: First personal reminder

```text
Welcome → Set up my reminders → Today empty state → Add medicine
→ Enter name and schedule → Review → Request notification permission
→ Save → Today shows next occurrence
```

If permission is denied, still save the schedule and show the reminder in Today. Explain how to enable notifications in device settings.

### Flow B: Record a dose

```text
Reminder or Today occurrence → Taken / Skipped
→ Persist event → Confirmation → Updated Today and History
```

Repeated taps on the same occurrence must not create duplicate dose events. A user can correct a mistaken status from the event detail/history.

### Flow C: Manage a family member on the same device

```text
Profile switcher → Add profile → Enter display name
→ Select that profile → Add medicine and schedule
→ Return to profile switcher to change profiles
```

Before completing profile setup, explain that profiles are stored on this device in the MVP. Separate-device caregiver sharing is a later feature.

### Flow D: Low supply

```text
Medicine detail → Set current supply and threshold
→ App updates estimated supply after user-recorded taken events
→ Show low-supply reminder when threshold is reached
```

The supply count is an estimate and should be editable; skipped and missed occurrences must not automatically decrement it.

## 8. State definitions

| State | Definition | User action |
| --- | --- | --- |
| Upcoming | Scheduled time is in the future | Wait or edit schedule |
| Due | Scheduled time is within the configured action window | Mark taken or skipped |
| Taken | User explicitly recorded the occurrence as taken | Correct if recorded in error |
| Skipped | User explicitly recorded that the occurrence was skipped | Review prescription/clinician guidance if unsure; app gives no dosing advice |
| Missed | Scheduled window passed with no user-recorded event | View history; no instruction to make up the dose |
| Paused | Medicine or schedule is inactive | Resume or edit |

The exact due window is a product decision to settle during implementation. It must be consistent across Today, notification actions, and missed-state derivation.

## 9. Important empty, error, and permission states

- No medicines: show one clear add action.
- No reminders today: show today's completion history and next scheduled date.
- Notification permission denied: schedules still work in-app; give steps to enable system notifications.
- Device time/time zone changed: recalculate future local reminders and show the active time zone in schedule editing when useful.
- Persistence failure: preserve form input where possible and clearly explain that save did not complete.
- No network: core MVP flows continue to work; show no fake sync indicators.
- No active profile: guide user to create/select one.

## 10. Accessibility and interaction principles

- Use readable type, strong contrast, and touch targets appropriate for one-handed use.
- Do not rely on color alone for dose status; pair color with text and icons.
- Support screen readers with meaningful labels for medicine, time, profile, and status.
- Use plain language, avoid unexplained medical or technical terms, and keep actions explicit.
- Keep critical actions reachable from the Today screen with minimal navigation.
- Provide a confirmation or undo path for accidental archive, deletion, or dose status changes.

## 11. Product acceptance criteria

The MVP is ready for a portfolio demonstration when:

1. A user can create a profile and add a medicine with one or more reminder times.
2. The saved schedule remains available after closing and reopening the app.
3. A local reminder can be scheduled, edited, paused, and canceled with the medicine schedule.
4. A user can mark an occurrence taken or skipped and see the change in Today and History.
5. Past unrecorded occurrences are labeled as inferred missed, not user-confirmed.
6. A user can add and switch between multiple on-device profiles without confusing their schedules.
7. Permission denial, empty data, and offline use have understandable states.
8. The app does not recommend starting, stopping, doubling, or changing a medicine dose.
9. Users can understand that the first MVP does not sync profiles to another device.

## 12. Design questions to settle before implementation

- What exact meaning and time window should `Due` use?
- Should the first design allow an optional amount/unit per schedule, or keep that as user-entered notes?
- Should profile selection be a persistent app-bar control or a dedicated profile screen?
- Which language should the first polished demo use, and should local-language support be included from the start?
- Should low-supply estimates decrement only after a dose is marked taken, and how should partial quantities be entered?

## Related documents

- [CareCircle Project Brief](FAMILY_MEDICINE_REMINDER_PROJECT_BRIEF.md)
- [Architecture Design](ARCHITECTURE_DESIGN.md)
