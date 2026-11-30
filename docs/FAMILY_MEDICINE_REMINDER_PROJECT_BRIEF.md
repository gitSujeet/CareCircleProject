# CareCircle — Project Brief

## Overview

CareCircle is a proposed mobile app for helping people remember their own medicines and, if they choose, coordinate medication reminders with family members or other trusted caregivers.

The app should support both solo use and shared family care. A person can manage their own schedule privately, or create a care circle and invite selected people to help view reminders and record dose status. The initial portfolio version can use local data; accounts, syncing, and notifications across devices can be added in a later backend phase.

## Problem

People may forget doses, lose track of whether a dose was taken, or run low on medicine. Family members who help someone manage medicines may not know whether another caregiver already gave or recorded a dose. Existing phone alarms can remind one person, but do not necessarily provide shared visibility or a clear history.

## Product goal

Make it simple to set up reminders, record dose status, and optionally coordinate with trusted caregivers, while keeping the person taking the medicine in control of their information.

## Intended users

- **Individual users:** Manage their own medicine reminders and history.
- **Family caregivers:** Help a relative remember medicines and see whether a dose has been recorded.
- **People receiving care:** Choose who can view or help manage their schedule, where they are able to do so.

## Core experience

### Personal mode

1. Add a medicine name and schedule based on the user's prescription or instructions from their clinician.
2. Set reminder times and, optionally, a supply quantity or refill threshold.
3. Receive a reminder and record the dose as taken, skipped, or missed.
4. Review a simple history and upcoming reminders.

### Family mode

1. Create a care profile for oneself or a family member.
2. Invite selected caregivers to view or help manage reminders.
3. Show dose status and who recorded each update, with timestamps.
4. Notify chosen caregivers when a dose has not been recorded, according to settings.
5. Allow the person receiving care, or their authorized representative, to revoke access.

## MVP scope

- Flutter mobile app for Android and iOS.
- Personal profile and optional family member profiles.
- Add, edit, pause, and remove medicine reminders.
- Flexible reminder schedule and local notifications.
- Dose actions: taken, skipped, or missed, with timestamp.
- Daily and weekly schedule views.
- Optional supply count and low-supply reminder.
- Clear onboarding and notification-permission handling.
- Local-first storage for the initial prototype.
- Sample data and a polished demo flow.

## Later phases

### Shared care and backend

- Secure accounts and syncing across devices.
- Invite and permission flows for family members or caregivers.
- Change history identifying who recorded an action.
- Configurable caregiver notifications.
- Encrypted backups and account recovery.

### Possible integrations

- Calendar or health-platform integrations, only where supported and appropriate.
- Refill ordering or pharmacy integrations, after validating user need and partner availability.
- Accessibility and language improvements based on user research.

## Safety boundaries

- The app records schedules entered by the user or provided by their clinician; it does not prescribe medicines, diagnose conditions, or recommend changing a dose.
- A reminder or a tap on “taken” is not proof that a medicine was actually taken.
- Missed-dose messages should direct users to their prescription or clinician's guidance, not tell them to double a dose or alter a schedule.
- Show the medicine name and details discreetly in notifications, with an option to hide sensitive text on a locked screen.
- Do not expose a person's medicine list to family members without that person's permission or appropriate authority.
- Provide clear controls to stop sharing and remove caregivers.

## Privacy principles

- Collect only information needed for reminders and sharing.
- Keep personal schedules private by default.
- Clearly explain what each invited caregiver can see and change.
- Make sharing optional and revocable.
- Protect stored data and use secure authentication when cloud sync is introduced.

## Possible revenue model

Revenue is a hypothesis to validate, not an assumption. Options to explore:

- **Freemium personal plan:** Basic reminders for one user are free; a paid plan may include multiple profiles, shared caregiver access, cloud backup, and advanced history.
- **Family plan:** One subscription covers multiple care profiles and authorized family members.
- **Organization plan (later):** Clinics, elder-care providers, or pharmacies may pay for a branded or managed patient-support option, if user research shows it helps their workflow.

Avoid making health data sales or intrusive advertising part of the business model. Any paid plan should offer clear value beyond essential safety-related reminders.

## Validation questions

- Who is the first target user: people managing their own medicines, adult children helping parents, or another caregiver group?
- What do people currently use: alarms, paper charts, messaging groups, or another app?
- Which reminder and sharing features solve a real recurring problem?
- Would users pay for shared family access or backup, and at what price?
- What notification behavior is helpful without causing alarm fatigue?
- What accessibility and language needs matter to the target users?

## Success measures to explore

- Users can create a reminder schedule without confusion.
- Users can distinguish taken, skipped, and missed doses.
- In family mode, caregivers can tell who recorded a dose and when.
- The person receiving care understands and controls who has access.
- Reminders are dependable, and users can easily adjust or pause them.

## Working assumption

CareCircle is a portfolio concept, not a medical device or clinical service. The first version is a reminder and record-keeping tool; it does not replace a clinician, pharmacist, prescription label, or emergency care.
