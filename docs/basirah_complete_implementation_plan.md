# Basirah Complete Implementation Plan

Project name: **بصيرة** / **Basirah**  
Slogan: **See.Debug.Rewire**  
Platform: **Flutter mobile app**  
Data model: **Offline-first local encrypted database**  
Primary purpose: Help the user observe urges, procrastination, goals, requirements, and daily execution patterns so they can debug behavior and rewire habits over time.

---

## 1. Core Philosophy

Basirah is not a productivity app that tries to capture attention. It is a quiet behavioral debugging tool.

The app should help the user:

1. **See** what is happening internally and externally.
2. **Debug** repeated patterns of craving, procrastination, avoidance, delay, and goal failure.
3. **Rewire** behavior through repeated awareness, urge surfing, daily commitments, reflection, and evidence-based review.

The app must feel:

- Calm, private, and trustworthy.
- Minimal but powerful.
- Fast to open, especially during a craving window.
- Secure enough for very personal data.
- Smooth and elegant without becoming playful, addictive, or noisy.
- Designed for long-term personal growth rather than short-term engagement metrics.

The app must avoid:

- Social features.
- Streak pressure as the main motivator.
- Bright attention-seeking UI.
- Cloud-first storage.
- Unnecessary internet usage.
- In-app AI analysis by default.
- Any analytics or tracking unless explicitly added later with consent.

---

## 2. Product Vision Summary

Basirah is a mobile self-observation system built around goals, requirements, daily work, cravings, procrastination, reports, and secure local history.

The central idea is that bad habits often happen inside a small thought window. If the user can immediately open the app, start a 90-second timer, observe the urge, record the context, and connect the event to the goal or requirement being affected, then over time the user can see patterns clearly.

The app turns repeated failures into structured data:

- What triggered the craving?
- Where was the user?
- What goal or requirement was affected?
- Was it internal or external?
- Did the user survive the 90 seconds?
- Did procrastination come from task confusion, fear, boredom, difficulty, or lack of clarity?
- Which requirements cause the most resistance?
- Which goals are realistic?
- Which days, environments, times, or contexts create the highest risk?
- How many times does the same craving or procrastination repeat within one short period?
- Which repeated cycles are most dangerous, most frequent, or most recoverable?

The app should help the user build a personal evidence base for lifelong improvement.

---

## 3. High-Level App Modules

The app will be implemented module by module.

| Module | Purpose |
| --- | --- |
| App Foundation | Flutter project setup, theme, routing, dependency injection, environment constants. |
| Security & Privacy | Database encryption, app lock, backup encryption, local-only defaults, privacy controls. |
| Local Database | Drift/SQLite schema, DAOs, migrations, indexes, seed/default values. |
| Goals | Create, update, track, complete, and review goals. |
| Requirements | Nested requirements/subrequirements linked to goals and logs. |
| Day Planning | Daily session type selection, top three commitments, work logs, end-of-day review. |
| 90-Second Urge Timer | Fast-access timer, haptics, reflective prompts, survival/failure/grey outcome. |
| Craving Logs | Craving catalog, occurrence tracking, and repeated craving cycles with context and result. |
| Procrastination Logs | Procrastination catalog, occurrence tracking, and repeated procrastination cycles tied to goal/requirement parts. |
| Cycle Groups | Optional user-defined grouping of related craving/procrastination cycles for pattern comparison. |
| Metrics & Insights | Local reports, charts, repeated patterns, cycle repetition analysis, likelihood indicators, daily/weekly/monthly summaries. |
| Export Reports | PDF and Markdown exports for day/week/month/year/custom/goal/requirement reports. |
| Backup & Restore | Local encrypted backups and optional encrypted Google Drive backup. |
| Rich Notes & Attachments | Rich text notes, checklists, images, and export support. |
| Settings | End-of-day time, privacy options, reminders, backup settings, export preferences. |
| Documentation | Module-wise and file-wise docs so development can continue later. |

---

## 4. Recommended Tech Stack

### 4.1 Main Framework

Use:

```yaml
flutter: stable
dart: stable
```

Reason:

- Cross-platform mobile development.
- Strong UI performance.
- Good local storage and native plugin ecosystem.
- Suitable for smooth minimal animations.

Initial target:

- Android first.
- iOS support kept in mind through package choices and architecture.

---

### 4.2 State Management

Use:

```yaml
flutter_riverpod
riverpod_annotation
riverpod_generator
```

Why Riverpod:

- Testable.
- Explicit dependency graph.
- Works well with feature-first architecture.
- Avoids heavy framework lock-in.
- Good for local database streams and screen state.
- Keeps business logic out of widgets.

Pattern:

- UI widgets read controllers/providers.
- Controllers call use cases or repositories.
- Repositories call DAOs/services.
- Database is exposed through providers.

---

### 4.3 Routing

Use:

```yaml
go_router
```

Why:

- Declarative routing.
- Deep-link ready if needed later.
- Works well with auth/app-lock redirects.
- Clear route definitions.

Main routes:

- `/onboarding`
- `/lock`
- `/home`
- `/goals`
- `/goals/:goalId`
- `/requirements/:requirementId`
- `/day/start`
- `/day/:dayId`
- `/urge-timer`
- `/logs/cravings`
- `/logs/procrastination`
- `/metrics`
- `/reports`
- `/settings`
- `/backup`

---

### 4.4 Local Database

Use:

```yaml
drift
sqlite3
path_provider
path
```

For encryption:

```yaml
sqlcipher_flutter_libs
flutter_secure_storage
```

Database choice: **Drift over SQLite**.

Why Drift:

- Strong typed SQL layer.
- Good migration support.
- Excellent for complex reports and metrics.
- Easier to query relationships between goals, requirements, days, cravings, and procrastination.
- Better fit than simple key-value storage because this app is analytics-heavy.

Security approach:

- Store all user data in an encrypted SQLite database using SQLCipher.
- Generate a random database encryption key on first launch.
- Store the database key in Android Keystore / iOS Keychain through `flutter_secure_storage`.
- Never hardcode the key.
- Add biometric/PIN app lock as an optional privacy layer.

Important note:

- Database encryption protects data at rest.
- App lock protects casual access.
- Encrypted backups protect exported data.
- Report exports may contain sensitive data, so the app must warn the user before exporting.

---

### 4.5 Data Classes and Serialization

Use:

```yaml
freezed
freezed_annotation
json_serializable
build_runner
```

Why:

- Immutable domain models.
- Safe enum handling.
- Better copy/update flows.
- Useful for export DTOs and backup format.

---

### 4.6 Notifications and Timezone

Use:

```yaml
flutter_local_notifications
timezone
```

Purpose:

- End-of-day reminders.
- Optional start-of-day review reminder.
- Optional backup reminder.

Rules:

- Notifications must be useful, rare, and user-controlled.
- No engagement spam.
- End-of-day time is defined by the user.

---

### 4.7 Haptics / Vibration

Use:

```yaml
vibration
```

Purpose:

- Start signal for 90-second timer.
- Gentle 15-second interval signals.
- Timer completion signal.

Rules:

- Haptics should be calming, not alarming.
- Provide a setting to disable haptics.

---

### 4.8 Charts and Metrics UI

Use:

```yaml
fl_chart
```

Why:

- Lightweight and customizable.
- Good for line charts, bar charts, pie/donut charts.
- No cloud dependency.

Charts:

- Craving frequency by time/day/week.
- Outcome ratio: survived / grey / failed.
- Procrastination time by goal/requirement.
- Work hours vs planned hours.
- Top triggers.
- Goal progress.
- Requirement resistance score.

---

### 4.9 Rich Notes and Inputs

Use:

```yaml
flutter_quill
image_picker
file_picker
```

Purpose:

- Rich details for goals, requirements, cravings, procrastination, day notes, reports.
- Support bold text, lists, checklists, simple structure, and images.

Storage:

- Store rich text as Quill Delta JSON.
- Store image attachments in the app documents directory.
- Store attachment metadata in the database.
- Export images into PDF when included in notes.

Privacy rule:

- Images can be sensitive; keep them local and include them in encrypted backups.

---

### 4.10 PDF / Markdown Export

Use:

```yaml
pdf
printing
markdown
share_plus
```

Purpose:

- Generate reports for:
  - Single day.
  - Week.
  - Month.
  - Year.
  - Custom date range.
  - Goal.
  - Requirement.
  - Craving pattern.
  - Procrastination pattern.

Export formats:

- `.md` for sending to an external LLM or reading/editing manually.
- `.pdf` for stable formatted reports.

Privacy rule:

- Exports should be manually triggered.
- App should display a privacy warning before sharing files.
- Exported report location should be user-controlled.

---

### 4.11 Backup and Restore

Use:

```yaml
archive
cryptography
google_sign_in
googleapis
extension_google_sign_in_as_googleapis_auth
```

Backup strategy:

1. Create encrypted local backup file first.
2. Optional: upload encrypted backup file to Google Drive if the user grants access.
3. Backups must be encrypted before leaving the device.
4. Google Drive should never receive plaintext data.

Backup file format:

```text
basirah-backup-YYYY-MM-DD-HH-mm.basirahbackup
```

Internal backup contents:

```text
manifest.json
database.sqlite.enc
attachments/
version.txt
```

Encryption:

- Use a backup passphrase or device-protected key depending on user choice.
- Prefer passphrase-based encryption for portable restore.
- Use authenticated encryption, for example AES-GCM via `cryptography`.

Restore rules:

- Verify manifest version.
- Decrypt backup.
- Validate database integrity.
- Allow restore preview before replacing local database.
- Keep a safety copy of current database before restore.

---

### 4.12 Local Auth / App Lock

Use:

```yaml
local_auth
flutter_secure_storage
```

Features:

- Optional biometric lock.
- Optional PIN fallback.
- Auto-lock after inactivity.
- Lock immediately when app goes to background if enabled.

Additional Android privacy:

- Enable secure screen mode to reduce screenshots/previews when app is locked or viewing sensitive content.

---

### 4.13 Icons and Visual Assets

Use:

```yaml
lucide_icons_flutter
flutter_svg
```

Style:

- Thin-line icons.
- Calm, minimal, non-cartoonish.
- Avoid dopamine-style badges unless truly useful.

---

### 4.14 Animations

Use mostly Flutter built-ins:

- `AnimatedSwitcher`
- `AnimatedOpacity`
- `AnimatedContainer`
- `TweenAnimationBuilder`
- `Hero` only where meaningful

Optional:

```yaml
flutter_animate
```

Animation rules:

- Keep transitions short: 150ms-300ms.
- Prefer fade/slide/scale subtly.
- No bouncing, confetti, gamified reward effects.
- Timer animation should be smooth and focused.

---

### 4.15 Package Stability and Long-Term Maintenance Policy

Basirah is intended to be a lifetime personal system, not a project that constantly demands attention. Package choices and update behavior must therefore prioritize stability, maintenance, and data safety over novelty.

### Package selection rules

Use a package only if it satisfies most of these conditions:

- Actively maintained.
- Widely used in the Flutter ecosystem.
- Compatible with Flutter stable.
- Has clear documentation.
- Has no unnecessary network behavior.
- Does not collect analytics by default.
- Supports Android and, where possible, iOS.
- Has a reasonable migration path if the package becomes unsupported.
- Solves a real need better than a small custom implementation.

Avoid packages that are:

- Experimental.
- Unmaintained.
- Too broad for the problem.
- UI-heavy in a way that controls the app design.
- Dependent on cloud services for core behavior.
- Likely to create lock-in around personal data.

### Dependency locking

The project should commit:

```text
pubspec.yaml
pubspec.lock
```

Reason:

- `pubspec.yaml` defines intended version ranges.
- `pubspec.lock` preserves the exact tested dependency versions.
- This makes the app reproducible later and avoids surprise breakage.

For app projects, `pubspec.lock` should be committed.

### Version constraints

Use conservative version ranges:

```yaml
package_name: ^major.minor.patch
```

But avoid updating just because updates exist. For critical packages such as database, encryption, backup, and authentication, update only after testing backup/restore and migrations.

Critical packages:

- `drift`
- `sqlite3`
- `sqlcipher_flutter_libs`
- `flutter_secure_storage`
- `cryptography`
- `local_auth`
- `google_sign_in`
- `googleapis`
- `flutter_quill`

### Planned package registry

This registry should be kept updated whenever a package is added, removed, or replaced.

| Package | Purpose | Criticality | Stability rule |
| --- | --- | --- | --- |
| `flutter_riverpod` | State management and dependency graph. | Medium | Keep business logic outside providers so it can be migrated if needed. |
| `riverpod_annotation` | Riverpod code-generation annotations. | Medium | Use only where it reduces boilerplate without hiding logic. |
| `riverpod_generator` | Generates Riverpod provider code. | Medium | Regenerate and test after upgrades. |
| `go_router` | App navigation and route guards. | Medium | Keep route names centralized for easier replacement. |
| `drift` | Typed database access, DAOs, migrations. | High | Upgrade rarely; test migrations and all database queries. |
| `sqlite3` | SQLite runtime support. | High | Upgrade only with database test pass. |
| `sqlcipher_flutter_libs` | Encrypted SQLite/SQLCipher support. | High | Upgrade only after testing encrypted DB open, backup, and restore. |
| `path_provider` | App-private storage paths. | High | Required for database, attachments, backups. Test platform paths. |
| `path` | Safe path construction. | Low | Stable utility dependency. |
| `flutter_secure_storage` | Stores database encryption key and secure settings. | High | Test fresh install, app reinstall behavior, and key retrieval. |
| `freezed` | Immutable model/code generation. | Medium | Generated code should not define app architecture. |
| `freezed_annotation` | Freezed annotations. | Medium | Keep version aligned with `freezed`. |
| `json_serializable` | JSON serialization for DTOs/backups. | Medium | Test backup/export JSON after upgrades. |
| `build_runner` | Code generation runner. | Medium | Development dependency; upgrade with generator packages. |
| `flutter_local_notifications` | End-of-day and reminder notifications. | Medium | Notifications are useful but app must work without them. |
| `timezone` | Correct notification scheduling. | Medium | Test end-of-day scheduling after upgrades. |
| `vibration` | Gentle timer haptics. | Low | Optional feature; app must work without vibration. |
| `fl_chart` | Local metrics charts. | Low/Medium | Metrics must also be readable as text/lists if charts break. |
| `flutter_quill` | Rich text notes. | High | Store notes in app-owned format wrapper; keep Markdown fallback. |
| `image_picker` | Add image attachments to notes. | Medium | Attachments are optional; test permissions and export. |
| `file_picker` | Select files/backups. | Medium | Test restore/export file selection. |
| `pdf` | PDF report generation. | Medium | Markdown export remains fallback if PDF breaks. |
| `printing` | PDF preview/print/share support. | Low/Medium | Manual file export should still work without printing. |
| `markdown` | Markdown report rendering/parsing support. | Medium | Markdown export is core for external LLM review. |
| `share_plus` | Share exported reports/backups. | Low/Medium | Manual save should remain possible. |
| `archive` | Backup archive packaging. | High | Backup format must be versioned and tested. |
| `cryptography` | Backup encryption. | High | Upgrade only after encryption/decryption compatibility tests. |
| `google_sign_in` | Optional Google Drive authentication. | Medium/High | Optional; local encrypted backup must remain primary. |
| `googleapis` | Google Drive API access. | Medium/High | Optional; isolate behind backup remote storage service. |
| `extension_google_sign_in_as_googleapis_auth` | Auth bridge for Google APIs. | Medium | Optional; test only when Drive backup is enabled. |
| `local_auth` | Biometric/PIN app lock support. | High | Test lock/unlock and fallback behavior. |
| `lucide_icons_flutter` | Minimal line icons. | Low | Easy to replace. |
| `flutter_svg` | SVG logo/assets. | Low | Keep critical UI usable without complex SVG dependency. |
| `flutter_animate` | Optional subtle animations. | Low | Do not depend on it for app logic. Built-in animations are fallback. |

### Update policy

Use a scheduled maintenance approach:

- Normal feature work should not include dependency upgrades unless needed.
- Patch/security updates can be done when necessary.
- Major version upgrades should be rare and planned.
- Before upgrading, create an encrypted backup and test restore.
- After upgrading, run database tests, migration tests, report generation tests, and backup/restore tests.

Suggested update frequency:

- Patch/security review: every 2-3 months.
- Major dependency review: every 6-12 months.
- Flutter SDK upgrade: only when stable and after reading breaking changes.

### Package abstraction rule

Any package that touches critical user data must be wrapped behind an app-owned service/interface.

Examples:

- Database access goes through DAOs/repositories, not widgets.
- Secure storage goes through `SecureStorageService`.
- Encryption goes through `BackupEncryptionService`.
- Google Drive goes through `BackupRemoteStorageService`.
- Notifications go through `NotificationService`.
- Rich notes go through app-owned note DTOs, not raw package objects everywhere.

This makes it possible to replace packages later without rewriting the whole app.

### Fallback strategy

For each critical package, document a fallback path:

| Area | Primary package | Fallback idea |
| --- | --- | --- |
| Database ORM | `drift` | Keep SQL schema readable; use raw SQLite queries if needed. |
| DB encryption | `sqlcipher_flutter_libs` | Keep encrypted backup export; migrate to another SQLCipher binding if needed. |
| Secure storage | `flutter_secure_storage` | Platform channel wrapper or alternative secure storage package. |
| Backup encryption | `cryptography` | Alternative audited crypto package while keeping backup format versioned. |
| Routing | `go_router` | App-owned route names make migration to Navigator possible. |
| State management | `flutter_riverpod` | Business logic remains in use cases/repositories, reducing UI rewrite risk. |
| Rich notes | `flutter_quill` | Store note data behind app-owned rich note model and allow plain Markdown export fallback. |
| Charts | `fl_chart` | Metrics remain query-based and can be shown as simple lists if charts break. |
| Google Drive | `googleapis` | Manual encrypted local backup remains the core backup path. |

### Long-term maintenance principle

If a feature increases future maintenance more than it improves the user’s ability to see, debug, or rewire behavior, it should not be added.

---

## 5. Architecture

Use a **feature-first clean architecture**.

This keeps the project understandable and expandable while making each module independently documented.

### 5.1 Architecture Layers

Each feature can contain:

```text
feature_name/
  domain/
    entities/
    repositories/
    usecases/
  data/
    repositories/
    mappers/
    dtos/
  presentation/
    screens/
    widgets/
    controllers/
```

Layer responsibilities:

| Layer | Responsibility |
| --- | --- |
| Presentation | Flutter UI, screens, widgets, controllers/providers. |
| Domain | Pure app rules, entities, use cases, validation. |
| Data | Drift DAOs, repository implementations, mappers, export DTOs. |
| Core | Shared infrastructure: database, security, theme, routing, utilities. |

### 5.2 Dependency Direction

Dependencies should flow inward:

```text
UI -> Controller -> UseCase -> Repository Interface -> Repository Implementation -> DAO/Service
```

Rules:

- Widgets should not directly use Drift tables.
- Business rules should not live inside widgets.
- Domain models should not depend on Flutter widgets.
- Database rows should be mapped to domain entities.
- Report generation should use read models/DTOs, not widget state.

---

## 6. Proposed Project Structure

```text
Basirah/
  README.md
  pubspec.yaml
  analysis_options.yaml
  .gitignore

  docs/
    basirah_complete_implementation_plan.md
    local/
      module_docs/
      file_docs/
      ai_handoff_notes.md

  lib/
    main.dart

    app/
      basirah_app.dart
      router/
        app_router.dart
        route_names.dart
      lifecycle/
        app_lifecycle_observer.dart

    core/
      constants/
        app_constants.dart
        app_durations.dart
      theme/
        app_colors.dart
        app_theme.dart
        app_typography.dart
        app_spacing.dart
      database/
        app_database.dart
        database_connection.dart
        tables/
          goals_table.dart
          requirements_table.dart
          day_tables.dart
          urge_tables.dart
          note_tables.dart
          backup_tables.dart
        daos/
          goals_dao.dart
          requirements_dao.dart
          days_dao.dart
          urge_logs_dao.dart
          metrics_dao.dart
      security/
        encryption_key_service.dart
        app_lock_service.dart
        secure_storage_service.dart
        privacy_screen_service.dart
      errors/
        app_failure.dart
        result.dart
      utils/
        date_time_utils.dart
        duration_utils.dart
        id_generator.dart
      widgets/
        basirah_card.dart
        basirah_button.dart
        basirah_text_field.dart
        empty_state.dart
        loading_view.dart
        confirmation_sheet.dart

    features/
      onboarding/
      home/
      goals/
      requirements/
      day_planning/
      urge_timer/
      craving_logs/
      procrastination_logs/
      cycle_groups/
      metrics/
      reports/
      backup_restore/
      settings/
      rich_notes/

  test/
    unit/
    widget/
    database/
    integration/
```

---

## 7. Feature-by-Feature Implementation Plan

## 7.1 App Foundation Module

### Purpose

Create the Flutter base project with clean routing, theme, dependency injection, and reusable UI components.

### Files

```text
lib/main.dart
lib/app/basirah_app.dart
lib/app/router/app_router.dart
lib/core/theme/app_colors.dart
lib/core/theme/app_theme.dart
lib/core/theme/app_typography.dart
lib/core/theme/app_spacing.dart
lib/core/widgets/*
```

### Responsibilities

- Initialize Flutter binding.
- Initialize database/security dependencies.
- Load user settings.
- Decide first route:
  - onboarding if first launch.
  - lock screen if app lock enabled.
  - home otherwise.
- Provide Riverpod root scope.
- Apply theme.

### Theme

Based on the project details:

```dart
primary: #2563EB
secondary: #14B8A6
accent: #312E81
background: #F8FAFC
surface: #FFFFFF
text: #0F172A
subtitle: #64748B
border: #E2E8F0
success: #22C55E
warning: #F59E0B
danger: #EF4444
```

Design principles:

- High readability.
- Soft surfaces.
- Generous spacing.
- No clutter.
- Calm blue/teal/indigo identity.
- Neural gradient used sparingly for brand moments and timer progress.

---

## 7.2 Onboarding Module

### Purpose

Set up the app without overwhelming the user.

### Screens

1. Welcome screen.
2. Philosophy screen: See.Debug.Rewire.
3. Privacy screen: local-first, encrypted data.
4. Security setup screen:
   - Enable app lock now or later.
   - Biometrics if available.
5. End-of-day time setup.
6. Optional backup explanation.
7. First goal creation prompt or skip to home.

### Data captured

- User preferred end-of-day time.
- App lock preference.
- Haptics preference.
- Backup reminder preference.
- Optional first grounding note for 90-second timer.

### UX rule

Onboarding should be short. The user can configure details later.

---

## 7.3 Home Module

### Purpose

The home screen is the fastest entry point into the most important actions.

### Main home elements

1. Large **90-second timer button**.
2. Today’s top three commitments.
3. Current day session status.
4. Quick access:
   - Start/continue day.
   - Add craving log.
   - Add procrastination log.
   - Add work entry.
5. Gentle reminder panel:
   - Yesterday’s main failure/craving.
   - Today’s risk to avoid.
   - One selected grounding note.

### Important rule

The 90-second button must be reachable immediately after app open.

Performance target:

- Home should render from cached/local data quickly.
- Avoid heavy report queries on first frame.

---

## 7.4 Goals Module

### Purpose

Allow the user to create and manage life goals with enough structure to understand why they matter and how they will be completed.

### Goal fields

Each goal should include:

- Title.
- Description: what is the goal?
- Why this goal was set.
- How the goal will be fulfilled.
- Date/time goal was created.
- Expected start date.
- Expected completion date.
- Minimum work hours.
- Minimum hours type:
  - per day.
  - per week.
  - total.
- Active days:
  - all days.
  - selected days of week.
- Status:
  - draft.
  - active.
  - paused.
  - completed.
  - failed.
  - abandoned.
- Progress strategy:
  - manual.
  - based on completed requirements.
  - based on worked hours.
- Final result review:
  - Did the user succeed?
  - Was it as expected?
  - Lessons learned.
  - Mistakes to avoid.
  - Improvements for future goals.

### Screens

- Goals list.
- Goal details.
- Create/edit goal.
- Goal requirements tree.
- Goal timeline.
- Goal review/completion screen.
- Goal report preview.

### Goal metrics

- Planned vs actual hours.
- Requirement completion ratio.
- Days worked.
- Missed planned days.
- Cravings linked to goal.
- Procrastination linked to goal.
- Most resistant requirement.
- Goal completion likelihood indicator.

### Completion likelihood

First implementation should use a transparent rule-based score, not AI.

Possible factors:

- Percentage of requirements completed.
- Days remaining vs estimated work remaining.
- Planned hours vs actual hours.
- Recent consistency.
- Number of failed cravings affecting goal.
- Procrastination time trend.
- Requirement importance weighting.

The app should display this as a helpful estimate, not as a truth.

Example labels:

- On track.
- Slightly at risk.
- High risk.
- Needs replanning.

---

## 7.5 Requirements Module

### Purpose

Break goals into requirements and subrequirements. Attach work, cravings, procrastination, and reflections to the exact part of the goal that is affected.

### Requirement fields

Each requirement should include:

- Goal ID.
- Parent requirement ID, nullable.
- Title.
- Explanation.
- Why this fits into the goal.
- Importance rating out of 10.
- Estimated timeline.
- Start date/time.
- Due date/time.
- Status:
  - not started.
  - active.
  - blocked.
  - completed.
  - completed late.
  - skipped.
- Completion date/time.
- Overall experience while working on it.
- What was learned.
- What caused difficulty.
- Sort order.

### Nested requirements

Requirements can contain nested requirements.

Rules:

- Avoid unlimited UI complexity.
- Database supports unlimited nesting through `parentRequirementId`.
- UI displays a collapsible tree.
- Reports show hierarchy clearly.

### Requirement metrics

- Total worked time.
- Planned vs actual time.
- Number of craving events attached.
- Number of procrastination events attached.
- Procrastination minutes.
- Completion delay.
- Resistance score.

### Resistance score

Rule-based estimate combining:

- Procrastination time.
- Number of procrastination events.
- Failed/grey craving outcomes while working on it.
- Low quality-of-time scores.
- Number of days it was planned but not completed.

---

## 7.6 Day Planning Module

### Purpose

Structure each day around selected goals/requirements and three non-negotiable commitments.

### Day types

The app supports:

1. Single goal day.
2. Multi goal day.
3. Single requirement day.
4. Multi requirement day.

The original idea mentions single goal leading to single/multi requirement and multi goal selecting each goal and requirements. The final implementation can model this cleanly as day plans with selected work targets.

### Day start flow

1. User taps `Start Day`.
2. Select day type.
3. Select goal(s) and/or requirement(s).
4. Define planned work hours.
5. Define the **three must-do commitments**:
   - title.
   - details.
   - optional linked goal/requirement.
6. Confirm day plan.

### Work entries

For each selected requirement or goal, the user can record:

- Worked hours/minutes.
- Quality of time score out of 10.
- What was worked on today.
- What was covered.
- What is left.
- Notes.
- Linked cravings.
- Linked procrastination.

### End-of-day flow

At user-defined end-of-day time:

1. Notification appears.
2. User opens end-of-day review.
3. For each top three commitment:
   - done.
   - partial.
   - missed.
   - reason.
4. For each selected work target:
   - actual worked time.
   - quality score.
   - progress note.
5. Review cravings/procrastination from the day.
6. Write final daily reflection:
   - What worked?
   - What failed?
   - What should be avoided tomorrow?
   - What is the main lesson?

### Next-day reminder

When starting a new day, the app should surface:

- Yesterday’s missed commitments.
- Repeated cravings.
- Repeated procrastination causes.
- One suggested avoidance/reminder note.

This should be displayed calmly and briefly.

---

## 7.7 90-Second Urge Timer Module

### Purpose

Create the fastest possible intervention when a craving or destructive thought window appears.

### Entry points

- Large button on home screen.
- Optional floating action button inside active day screens.
- Optional quick action/shortcut later.

### Timer flow

1. User taps the timer button.
2. App immediately starts a 90-second countdown.
3. Gentle vibration confirms start.
4. A grounding note appears.
5. Every 15 seconds:
   - subtle haptic signal.
   - note can rotate or advance.
   - user may add a quick one-tap intensity value.
6. After the first 15 seconds, a reflective modal/stepper can open while timer continues.
7. At 90 seconds:
   - completion signal.
   - user records outcome:
     - survived.
     - failed.
     - grey/partial.
8. User completes craving/procrastination form.

### Important UX decision

The modal after 15 seconds should not make the user lose the urge-surfing state. It should be low friction:

- First ask only: `Craving` or `Procrastination`?
- Then collect more detail after timer completes.
- Allow `Finish later` but mark the event as incomplete.

### Timer data captured

- Start time.
- End time.
- Duration completed.
- Whether timer was interrupted.
- Intensity at start/middle/end if entered.
- Notes shown.
- Outcome.
- Linked craving or procrastination event.

### Grounding notes

The user can create notes such as:

- “This is only a wave. Let it pass.”
- “Do not negotiate inside the first 90 seconds.”
- “Observe the thought. Do not become it.”

The app should allow multiple custom notes and rotate them every 15 seconds.

---

## 7.8 Craving Logs Module

### Purpose

Track recurring cravings/bad habit urges, each specific occurrence, and repeated craving cycles.

There are three related concepts:

1. **Craving type/catalog item**: the repeated craving identity.
2. **Craving cycle**: a short repeated wave/episode where the same or related craving may happen multiple times within minutes or hours.
3. **Craving event/occurrence**: one specific craving hit inside or outside a cycle.

This distinction is important because cravings often do not happen only once per day. A single vulnerable period may contain many repeated urge waves. Basirah must capture both the individual hits and the larger cycle they belong to.

### Craving catalog fields

- Name.
- Explanation.
- Created date/time.
- Active/inactive.
- Optional category.
- Optional default coping note.

### Craving cycle fields

A craving cycle represents a repeated urge episode.

Each cycle should include:

- Cycle title, generated or user-defined.
- Primary craving catalog ID, nullable if mixed.
- Optional cycle group ID.
- Day plan ID, nullable.
- Linked goal ID, nullable.
- Linked requirement ID, nullable.
- Started at.
- Ended at, nullable until closed.
- Cycle status:
  - active.
  - resolved.
  - abandoned.
  - unresolved.
- Total event count, generated by query.
- Survived count, generated by query.
- Failed count, generated by query.
- Grey/partial count, generated by query.
- Highest intensity, generated by query.
- Average intensity, generated by query.
- Main trigger summary.
- Final cycle outcome.
- Cycle reflection.
- What finally stopped or weakened the cycle.

A cycle can be created automatically when the timer starts, or manually when the user notices that the same craving keeps repeating.

### Craving event fields

Each occurrence should include:

- Craving catalog ID or new craving name.
- Craving cycle ID, nullable.
- Date/time occurred.
- Sequence number inside cycle, generated or assigned.
- Minutes since previous event in same cycle, generated by query.
- Linked goal ID, nullable.
- Linked requirement ID, nullable.
- Linked day ID, nullable.
- Internal or external cause.
- Location description.
- Environment description.
- Number of people around.
- Temperature:
  - hot.
  - normal.
  - cold.
  - unknown.
- Trigger description.
- Intensity out of 10.
- Outcome:
  - survived.
  - failed.
  - grey/partial.
- What happened.
- Experience description.
- What helped.
- What made it worse.
- Last occurrence summary, generated by query.
- Last outcome, generated by query.

### Craving screens

- Craving catalog list.
- Craving detail with history.
- Craving cycle list.
- Craving cycle detail with event timeline.
- Add/edit craving event.
- Event detail.
- Craving patterns.

### Pattern metrics

- Most common cravings.
- Most failed cravings.
- Most survived cravings.
- Most repeated cravings inside cycles.
- Average number of events per craving cycle.
- Shortest/longest cycle duration.
- Time gap between repeated events in a cycle.
- Cycles with highest failure ratio.
- Cycles with best recovery ratio.
- Time-of-day clustering.
- Day-of-week clustering.
- Location/environment triggers.
- Goal/requirement most affected.
- Recent trend.

---

## 7.9 Procrastination Logs Module

### Purpose

Track when the task itself creates delay, avoidance, confusion, resistance, and repeated procrastination cycles.

Like cravings, procrastination has:

1. **Procrastination type/catalog item**.
2. **Procrastination cycle**: a repeated avoidance loop where the user returns to delay multiple times before fully resuming work.
3. **Procrastination event/occurrence**: one specific delay/avoidance episode inside or outside a cycle.

### Procrastination catalog fields

- Name.
- Description.
- Common cause.
- Suggested fix.
- Created date/time.
- Active/inactive.

### Procrastination cycle fields

A procrastination cycle represents a repeated avoidance loop around a goal, requirement, or requirement part.

Each cycle should include:

- Cycle title, generated or user-defined.
- Primary procrastination catalog ID, nullable if mixed.
- Optional cycle group ID.
- Day plan ID, nullable.
- Linked goal ID.
- Linked requirement ID.
- Started at.
- Ended at, nullable until closed.
- Cycle status:
  - active.
  - resolved.
  - abandoned.
  - unresolved.
- Total event count, generated by query.
- Total procrastination minutes, generated by query.
- Longest event duration, generated by query.
- Main delayed task/requirement part.
- Main reason this loop kept repeating.
- Final cycle outcome.
- What finally broke the cycle.
- Cycle reflection.

A cycle can be created automatically when multiple procrastination events are logged close together for the same goal/requirement, or manually by the user.

### Procrastination event fields

- Procrastination cycle ID, nullable.
- Date/time started.
- Date/time ended, nullable.
- Sequence number inside cycle, generated or assigned.
- Minutes since previous event in same cycle, generated by query.
- Duration minutes.
- Linked goal ID.
- Linked requirement ID.
- Which part of the requirement caused procrastination.
- Why that part caused procrastination.
- Emotional state.
- Difficulty rating out of 10.
- Clarity rating out of 10.
- Energy rating out of 10.
- What finally fixed it.
- How the user came back.
- Outcome:
  - returned to work.
  - delayed but completed later.
  - lost the session.
  - unresolved.
- Notes.

### Metrics

- Procrastination time by requirement.
- Most common causes.
- Most effective fixes.
- Requirements with high resistance.
- Procrastination trend per week/month.
- Most repeated procrastination cycles.
- Average events per procrastination cycle.
- Average cycle duration.
- Cycles that repeatedly return after the user resumes work.
- Requirement parts that create the strongest repeated avoidance loops.

---

## 7.10 Cycle Groups Module

### Purpose

Allow the user to optionally group related craving and procrastination cycles so patterns can be compared at a higher level.

Grouping is optional. The app should work perfectly without it, but it becomes useful when the user notices that multiple cravings or procrastination loops belong to the same broader life pattern.

### Examples

- “Evening dopamine loop.”
- “Avoiding difficult coding tasks.”
- “Phone/social media escape.”
- “Fear of starting hard requirement.”
- “Stress after interruption.”

### Group fields

- Name.
- Description.
- Group type:
  - craving.
  - procrastination.
  - mixed.
- Color/icon, optional.
- Active/inactive.
- Created date/time.

### Group behavior

- A craving cycle can belong to one optional group.
- A procrastination cycle can belong to one optional group.
- Events inherit group context through their cycle.
- User can change or remove a group later.
- Reports should show grouped and ungrouped cycles separately.

### Group metrics

- Most repeated groups.
- Total events inside each group.
- Total cycles inside each group.
- Failure/survival ratio per group.
- Total procrastination minutes per group.
- Goals/requirements most affected by each group.
- Time windows where each group appears most.

---

## 7.11 Metrics and Insights Module

### Purpose

Help the user see patterns without needing external AI for basic understanding.

### Principles

- Metrics must be transparent.
- Avoid shaming language.
- Use calm wording.
- Show causes and patterns, not just scores.

### Dashboard sections

1. Today.
2. This week.
3. Goals status.
4. Requirement resistance.
5. Craving patterns.
6. Procrastination patterns.
7. Cycle repetition analysis.
8. Optional cycle groups.
9. Time allocation.
10. Reports/export shortcuts.

### Example insights

- “Your most repeated craving this week happened in the evening.”
- “This craving repeated 5 times inside one cycle yesterday.”
- “Requirement X has the highest procrastination time.”
- “This procrastination cycle returned 3 times after you resumed work.”
- “You survived 70% of recorded urges this month.”
- “Most failed events happened when environment was noisy or crowded.”
- “Your planned hours for Goal A are higher than your actual recent average.”

### Implementation

Use SQL queries and local aggregation.

Cycle-level queries are especially important. The app should calculate:

- Events per cycle.
- Repeated cycles by craving/procrastination type.
- Repeated cycles by optional group.
- Average time gap between events in the same cycle.
- Cycle duration.
- Failure/grey/survival ratios inside cycles.
- Which goals and requirements are affected by the most repeating cycles.

Avoid AI/internet-based insights inside the app for now.

---

## 7.12 Reports Module

### Purpose

Generate complete structured exports so the user can review independently or share with an external LLM.

### Report types

1. Daily report.
2. Weekly report.
3. Monthly report.
4. Yearly report.
5. Custom date range report.
6. Goal report.
7. Requirement report.
8. Craving pattern report.
9. Procrastination pattern report.
10. Cycle repetition report.
11. Optional cycle group report.

### Report formats

- Markdown.
- PDF.

### Daily report contents

- Date.
- Day type.
- Three commitments and results.
- Selected goals/requirements.
- Work entries.
- Hours planned vs worked.
- Quality-of-time ratings.
- Cravings.
- Craving cycles and event counts.
- Procrastination events.
- Procrastination cycles and event counts.
- Lessons.
- Tomorrow risks.

### Weekly/monthly/yearly report contents

- Summary.
- Goals worked on.
- Requirements worked on.
- Total planned hours.
- Total worked hours.
- Daily commitment completion.
- Most common cravings.
- Most repeated craving cycles.
- Most common procrastination causes.
- Most repeated procrastination cycles.
- Optional group summaries.
- Repeated triggers.
- Best recovery strategies.
- Major lessons.

### Goal report contents

- Goal details.
- Why goal was set.
- Fulfillment plan.
- Timeline.
- Requirements tree.
- Requirement status and details.
- Every day spent on goal.
- Every hour spent on goal.
- Cravings linked to goal.
- Craving cycles linked to goal.
- Procrastination linked to goal.
- Procrastination cycles linked to goal.
- Final result if completed.
- Lessons and mistakes.

### Requirement report contents

- Requirement details.
- Parent/child requirements.
- Work history.
- Cravings attached.
- Craving cycles attached.
- Procrastination attached.
- Procrastination cycles attached.
- Time spent.
- Quality scores.
- Completion status.
- Lessons.

### Report privacy

Before exporting:

- Display warning: reports can contain sensitive personal information.
- Ask where to save/share.
- Do not auto-upload reports.

---

## 7.13 Backup and Restore Module

### Purpose

Protect user data from loss while preserving privacy.

### Backup types

1. Manual local encrypted backup.
2. Scheduled local encrypted backup.
3. Optional Google Drive encrypted backup.

### Backup flow

1. User opens Backup screen.
2. App shows last backup date.
3. User selects `Create backup`.
4. App asks for backup passphrase if portable backup is enabled.
5. App exports encrypted backup file.
6. User chooses local save location or Google Drive upload.

### Google Drive rules

- Only after explicit user consent.
- Upload encrypted backup only.
- Prefer Google Drive app data folder if suitable.
- Explain that Google receives encrypted file, not readable app data.

### Restore flow

1. User selects backup file.
2. App asks passphrase if needed.
3. App decrypts and validates backup.
4. App shows backup date/version summary.
5. App creates safety copy of current state.
6. App restores.
7. App restarts database connection.

---

## 7.14 Settings Module

### Purpose

Control privacy, reminders, theme, backup, and timer behavior.

### Settings sections

1. Privacy & security:
   - app lock.
   - biometric unlock.
   - auto-lock duration.
   - hide app preview.
   - export warning toggle, default on.
2. Timer:
   - haptics on/off.
   - 15-second interval on/off.
   - grounding notes.
3. Day planning:
   - end-of-day time.
   - default day type.
   - default minimum work hours.
4. Backups:
   - local backup schedule.
   - Google Drive connection.
   - backup passphrase settings.
5. Appearance:
   - light theme first.
   - dark theme later.
   - reduced motion.
6. Data:
   - export all data.
   - delete all data.
   - database health/integrity check.

---

## 8. Database Schema Plan

The database should use UUID/text IDs for easier backup/restore and safer merging later.

### 8.1 Common Fields

Most tables should include:

- `id` TEXT primary key.
- `createdAt` DATETIME.
- `updatedAt` DATETIME.
- `deletedAt` DATETIME nullable for soft delete where useful.

Soft delete should be used for core user records so accidental deletion can be handled later.

---

### 8.2 Database Migration, Backward Compatibility, and Schema Stability

Basirah stores deeply personal lifetime data. Database stability is one of the most important engineering requirements. The app must be designed so future updates can add features without corrupting old data or forcing constant maintenance.

### Core rules

1. Never make destructive schema changes directly.
2. Never delete user data during migration unless the user explicitly requested deletion.
3. Always migrate forward from older schema versions to the newest version.
4. Keep migrations deterministic and repeatable.
5. Keep every released schema version documented.
6. Test migrations with realistic sample data before release.
7. Always create or recommend an encrypted backup before risky migrations.
8. Prefer additive schema changes over breaking changes.

### Schema versioning

Drift should use a single database `schemaVersion` integer.

Example policy:

```dart
@override
int get schemaVersion => 1;
```

Every time the database schema changes after a release, increment the version:

```text
v1 -> initial schema
v2 -> add craving/procrastination cycle groups
v3 -> add report template preferences
v4 -> add extra metrics cache table
```

Schema versions must be documented in:

```text
docs/local/module_docs/database.md
```

Each version entry should include:

- Version number.
- Date.
- Reason for change.
- Tables added.
- Columns added.
- Indexes added.
- Data migrations performed.
- Backward compatibility notes.
- Test data used.

### Migration style

Prefer additive migrations:

- Add new nullable columns.
- Add new tables.
- Add new indexes.
- Add new enum values carefully.
- Backfill derived data where safe.

Avoid:

- Dropping columns.
- Renaming columns without compatibility handling.
- Changing meaning of existing fields.
- Changing enum string values that are already stored.
- Changing primary keys.
- Reusing old deleted fields for a new meaning.

### Safe migration examples

Safe:

```text
Add `cycleGroupId` nullable column to `craving_cycles`.
Add new `cycle_groups` table.
Add index on `cravingCycleId`.
```

Risky:

```text
Rename `craving_events.outcome` to `result` without a compatibility migration.
Change stored value `grey` to `partial` without mapping old values.
Delete old notes because a new note model exists.
```

### Rename strategy

If a field must be renamed:

1. Add the new column.
2. Copy data from old column to new column.
3. Keep old column for at least one stable release if possible.
4. Update app code to read from the new column with fallback to old data.
5. Only remove old column later through a carefully tested table rebuild.

SQLite does not always support every complex alteration safely, so table rebuilds should be rare.

### Enum stability

Enums stored in the database should be stored as stable strings, not changing display labels.

Example:

```text
survived
failed
grey
unknown
```

If UI wording changes from `grey` to `partial`, the stored value can remain `grey`, while the UI displays `Partial`. This avoids data migration just for wording changes.

Rules:

- Never rename stored enum values casually.
- Add new values instead of changing old meanings.
- Unknown values should be handled safely by mapping to `unknown` rather than crashing.

### Backward compatibility with old data

The app should be able to open old local databases and old backups through migrations.

When reading data:

- Treat nullable fields safely.
- Treat missing optional relationships safely.
- Do not assume old records have new fields populated.
- Display `Unknown`, `Not set`, or `Not recorded` instead of failing.
- Allow reports to include old data even if newer fields are absent.

Example:

If cycle tracking is added after some craving events already exist, old craving events can have `cravingCycleId = null`. Reports should still show those events under `Ungrouped / no cycle`.

### Backup compatibility

Backup files should have their own format version, separate from database schema version.

Backup manifest example:

```json
{
  "app": "Basirah",
  "backupFormatVersion": 1,
  "databaseSchemaVersion": 3,
  "createdAt": "2026-07-04T10:30:00Z",
  "containsAttachments": true
}
```

Restore rules:

- If backup schema is older than current app schema, restore then migrate forward.
- If backup schema is newer than current app schema, do not restore blindly.
- Show a clear message: app update is required to restore this backup.
- Never partially restore a backup if schema validation fails.
- Keep a safety copy of current database before restore.

### Migration testing requirements

For each schema version after first release, create tests for:

- Fresh database creation at latest version.
- Migration from previous version to latest.
- Migration from every supported old version to latest when practical.
- Data preservation for goals, requirements, days, cravings, procrastinations, cycles, reports, settings, and attachments.
- Index/query behavior after migration.
- Backup created on old version and restored on new version.

Maintain test fixtures:

```text
test/fixtures/databases/schema_v1.sqlite
test/fixtures/databases/schema_v2.sqlite
test/fixtures/backups/backup_format_v1.basirahbackup
```

These fixtures are important because this project is long-term. They protect against future changes silently breaking old personal data.

### Migration implementation pattern

Use Drift migration strategy:

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  onCreate: (m) async {
    await m.createAll();
  },
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      // Add v2 changes.
    }
    if (from < 3) {
      // Add v3 changes.
    }
  },
  beforeOpen: (details) async {
    await customStatement('PRAGMA foreign_keys = ON');
  },
);
```

Rules:

- Do not use one large migration block for all versions.
- Use clear `if (from < version)` steps.
- Each version step should be documented.
- Migration code should be boring and explicit.
- Avoid clever dynamic schema changes.

### Data integrity rules

Use foreign keys where safe, but avoid cascading deletes that could accidentally erase large personal histories.

Recommended behavior:

- Prefer soft delete for goals, requirements, catalog items, and cycle groups.
- Keep event history even if a goal is archived/deleted.
- Use nullable foreign keys where old data or deleted parent records may exist.
- Use `ON DELETE SET NULL` for many historical links rather than cascade delete.
- Only cascade delete truly dependent technical records if user explicitly deletes that parent.

Examples:

- If a goal is deleted, craving events should not disappear.
- If a requirement is deleted, old procrastination events should remain visible as historical records.
- If a cycle group is deleted, cycles should become ungrouped instead of deleted.

### Schema documentation requirement

After every schema change, update:

```text
docs/local/module_docs/database.md
docs/local/ai_handoff_notes.md
```

The database documentation must include:

- Current schema version.
- Table list.
- Relationship map.
- Migration history.
- Known compatibility decisions.
- Backup format compatibility.

### Stability over perfect design

Once the app has real user data, avoid restructuring the schema just because a cleaner design is possible. Prefer stable, compatible additions unless there is a serious correctness, security, or performance reason.

The database should be treated like a personal archive, not a temporary development artifact.

---

### 8.3 Tables

### `goals`

- `id`
- `title`
- `descriptionDeltaJson`
- `whyDeltaJson`
- `fulfillmentPlanDeltaJson`
- `createdAt`
- `expectedStartAt`
- `expectedEndAt`
- `minimumHoursValue`
- `minimumHoursPeriod`
- `activeDaysMask`
- `status`
- `progressStrategy`
- `completedAt`
- `finalResultDeltaJson`
- `lessonsDeltaJson`
- `mistakesToAvoidDeltaJson`
- `futureImprovementsDeltaJson`
- `sortOrder`
- `updatedAt`
- `deletedAt`

### `requirements`

- `id`
- `goalId`
- `parentRequirementId`
- `title`
- `descriptionDeltaJson`
- `whyFitsDeltaJson`
- `importanceRating`
- `expectedStartAt`
- `expectedEndAt`
- `startedAt`
- `completedAt`
- `status`
- `overallExperienceDeltaJson`
- `lessonsDeltaJson`
- `sortOrder`
- `createdAt`
- `updatedAt`
- `deletedAt`

### `day_plans`

- `id`
- `localDate`
- `dayType`
- `title`
- `plannedStartAt`
- `plannedEndAt`
- `endOfDayAt`
- `status`
- `summaryDeltaJson`
- `reflectionDeltaJson`
- `tomorrowRiskDeltaJson`
- `createdAt`
- `updatedAt`

### `day_targets`

Represents each selected goal/requirement for a day.

- `id`
- `dayPlanId`
- `goalId`
- `requirementId`
- `plannedMinutes`
- `actualMinutes`
- `qualityRating`
- `noteDeltaJson`
- `coveredDeltaJson`
- `leftDeltaJson`
- `status`
- `createdAt`
- `updatedAt`

### `day_commitments`

The three must-do things.

- `id`
- `dayPlanId`
- `title`
- `detailsDeltaJson`
- `linkedGoalId`
- `linkedRequirementId`
- `status`
- `resultNoteDeltaJson`
- `sortOrder`
- `createdAt`
- `updatedAt`

### `work_entries`

- `id`
- `dayPlanId`
- `goalId`
- `requirementId`
- `startedAt`
- `endedAt`
- `workedMinutes`
- `qualityRating`
- `whatWorkedOnDeltaJson`
- `coveredDeltaJson`
- `leftDeltaJson`
- `noteDeltaJson`
- `createdAt`
- `updatedAt`

### `grounding_notes`

- `id`
- `title`
- `body`
- `isActive`
- `sortOrder`
- `createdAt`
- `updatedAt`

### `urge_timer_sessions`

- `id`
- `startedAt`
- `endedAt`
- `completedDurationSeconds`
- `wasCompleted`
- `wasInterrupted`
- `initialIntensity`
- `midIntensity`
- `finalIntensity`
- `outcome`
- `selectedType`
- `cravingCycleId`
- `cravingEventId`
- `procrastinationCycleId`
- `procrastinationEventId`
- `createdAt`
- `updatedAt`

### `craving_catalog`

- `id`
- `name`
- `explanationDeltaJson`
- `category`
- `defaultCopingNoteDeltaJson`
- `isActive`
- `createdAt`
- `updatedAt`
- `deletedAt`

### `cycle_groups`

Optional grouping for related craving/procrastination cycles.

- `id`
- `name`
- `descriptionDeltaJson`
- `groupType`
- `colorValue`
- `iconName`
- `isActive`
- `createdAt`
- `updatedAt`
- `deletedAt`

### `craving_cycles`

A repeated craving episode that can contain many craving events.

- `id`
- `title`
- `primaryCravingCatalogId`
- `cycleGroupId`
- `dayPlanId`
- `goalId`
- `requirementId`
- `startedAt`
- `endedAt`
- `status`
- `mainTriggerDeltaJson`
- `finalOutcome`
- `reflectionDeltaJson`
- `whatStoppedItDeltaJson`
- `createdAt`
- `updatedAt`

### `craving_events`

- `id`
- `cravingCatalogId`
- `cravingCycleId`
- `dayPlanId`
- `goalId`
- `requirementId`
- `occurredAt`
- `sequenceInCycle`
- `causeType`
- `locationText`
- `environmentDeltaJson`
- `peopleAroundCount`
- `temperatureType`
- `triggerDeltaJson`
- `intensityRating`
- `outcome`
- `whatHappenedDeltaJson`
- `experienceDeltaJson`
- `whatHelpedDeltaJson`
- `whatMadeWorseDeltaJson`
- `createdAt`
- `updatedAt`

### `procrastination_catalog`

- `id`
- `name`
- `descriptionDeltaJson`
- `commonCauseDeltaJson`
- `suggestedFixDeltaJson`
- `isActive`
- `createdAt`
- `updatedAt`
- `deletedAt`

### `procrastination_cycles`

A repeated avoidance loop that can contain many procrastination events.

- `id`
- `title`
- `primaryProcrastinationCatalogId`
- `cycleGroupId`
- `dayPlanId`
- `goalId`
- `requirementId`
- `startedAt`
- `endedAt`
- `status`
- `mainDelayedPartDeltaJson`
- `mainRepeatReasonDeltaJson`
- `finalOutcome`
- `whatBrokeCycleDeltaJson`
- `reflectionDeltaJson`
- `createdAt`
- `updatedAt`

### `procrastination_events`

- `id`
- `procrastinationCatalogId`
- `procrastinationCycleId`
- `dayPlanId`
- `goalId`
- `requirementId`
- `startedAt`
- `sequenceInCycle`
- `endedAt`
- `durationMinutes`
- `requirementPartDeltaJson`
- `whyThisPartCausedDelayDeltaJson`
- `emotionalState`
- `difficultyRating`
- `clarityRating`
- `energyRating`
- `whatFixedItDeltaJson`
- `howReturnedDeltaJson`
- `outcome`
- `noteDeltaJson`
- `createdAt`
- `updatedAt`

### `attachments`

- `id`
- `ownerType`
- `ownerId`
- `fileName`
- `relativePath`
- `mimeType`
- `fileSizeBytes`
- `createdAt`
- `updatedAt`

### `reports`

- `id`
- `reportType`
- `format`
- `title`
- `dateRangeStart`
- `dateRangeEnd`
- `goalId`
- `requirementId`
- `filePath`
- `createdAt`

### `backup_history`

- `id`
- `backupType`
- `destination`
- `fileName`
- `createdAt`
- `status`
- `errorMessage`

### `app_settings`

Key-value settings table.

- `key`
- `valueJson`
- `updatedAt`

---

## 9. Important Enums

### Goal status

```text
draft
active
paused
completed
failed
abandoned
```

### Requirement status

```text
notStarted
active
blocked
completed
completedLate
skipped
```

### Day type

```text
singleGoal
multiGoal
singleRequirement
multiRequirement
```

### Day status

```text
planned
active
reviewDue
completed
missed
```

### Commitment status

```text
pending
done
partial
missed
```

### Urge outcome

```text
survived
failed
grey
unknown
```

### Cause type

```text
internal
external
mixed
unknown
```

### Temperature type

```text
hot
normal
cold
unknown
```

### Procrastination outcome

```text
returnedToWork
delayedButCompleted
lostSession
unresolved
```

---

## 10. User Flow Map

```mermaid
flowchart TD
    A[Open Basirah] --> B{App locked?}
    B -->|Yes| C[Unlock]
    B -->|No| D[Home]
    C --> D
    D --> E[Start 90-second timer]
    D --> F[Start or continue day]
    D --> G[Goals]
    D --> H[Metrics]
    D --> I[Reports]

    E --> J[Timer starts immediately]
    J --> K[15-second gentle prompt]
    K --> L{Craving or procrastination?}
    L --> M[Craving event]
    L --> N[Procrastination event]
    M --> O[Outcome and context]
    N --> O
    O --> D

    F --> P[Choose day type]
    P --> Q[Select goals and requirements]
    Q --> R[Set three commitments]
    R --> S[Work entries during day]
    S --> T[End-of-day review]
    T --> U[Tomorrow risks and lessons]
    U --> D
```

---

## 11. UX/UI Direction

### 11.1 Visual Identity

Use the cold palette:

- Blue for intelligence/insight.
- Teal for growth/neuroplasticity.
- Indigo for depth/debugging.
- Soft background for calm.

Brand gradient:

```text
#14B8A6 -> #2563EB -> #312E81
```

Use gradient only for:

- App logo/splash.
- Timer progress ring.
- Primary empty states.
- Report cover page.

### 11.2 Layout Style

- Cards with soft borders.
- Large readable typography.
- Clear hierarchy.
- Avoid dense forms by using step-based input.
- Use progressive disclosure.
- Keep the home screen extremely simple.

### 11.3 Interaction Style

- Smooth transitions.
- Bottom sheets for quick capture.
- Full-screen forms only for deep editing.
- Autosave drafts where possible.
- No unnecessary confirmation dialogs.
- Confirm only destructive actions and sensitive exports.

### 11.4 Forms

Long forms should be split into steps:

Example craving form:

1. Select craving.
2. Context.
3. Trigger and intensity.
4. Outcome.
5. Reflection.

This prevents emotional overload during a craving.

---

## 12. Security and Privacy Plan

### 12.1 Privacy Defaults

Default behavior:

- No internet required.
- No cloud sync.
- No analytics.
- No crash reporting to third-party services.
- No AI API calls.
- No automatic report sharing.

### 12.2 Data at Rest

- Use encrypted local SQLite database.
- Store encryption key in secure storage.
- Attachments should be stored in app-private directory.
- Sensitive exports and backups should be encrypted if stored for backup.

### 12.3 App Access

- Optional app lock.
- Optional biometric unlock.
- Auto-lock on background or after timeout.
- Hide app preview in app switcher when privacy setting is enabled.

### 12.4 Backups

- Always encrypt before backup upload.
- Google Drive backup is opt-in.
- Plain reports are separate from encrypted backups and manually exported.

### 12.5 Data Deletion

Settings should include:

- Delete one goal.
- Delete one event.
- Delete all data.
- Delete attachments.
- Delete backups from local device.

Destructive flows require confirmation.

---

## 13. Performance Plan

The app must load fast.

### Startup performance

- Initialize only essential services at startup.
- Do not run heavy metrics queries before first frame.
- Cache lightweight home summary.
- Use lazy loading for charts and reports.

### Database performance

Add indexes for:

- `goalId`.
- `requirementId`.
- `dayPlanId`.
- `cravingCycleId`.
- `procrastinationCycleId`.
- `cycleGroupId`.
- `occurredAt` / `startedAt`.
- `status`.
- `localDate`.

Use paginated lists for:

- Events.
- Reports.
- Long goal histories.

### Report generation

- Generate large PDF/Markdown reports asynchronously.
- Use background isolate if report generation becomes heavy.
- Show progress indicator for long exports.

### Animation performance

- Use simple implicit animations.
- Avoid heavy shader effects.
- Avoid large animated backgrounds.

---

## 14. Documentation Strategy

Documentation is a core project requirement.

### 14.1 Documentation Locations

Use:

```text
docs/
  basirah_complete_implementation_plan.md
  local/
    module_docs/
    file_docs/
    ai_handoff_notes.md
```

Because the user said GitHub upload is not necessary for these docs, later we can add this to `.gitignore` if desired:

```gitignore
docs/local/
```

The main plan can stay versioned if useful, while private handoff notes can remain local.

### 14.2 Module Documentation

Each module should have a module doc:

```text
docs/local/module_docs/goals.md
docs/local/module_docs/day_planning.md
docs/local/module_docs/urge_timer.md
```

Each module doc should include:

- What the module does.
- Why it exists.
- How it fits the overall philosophy.
- Main screens.
- Main data models.
- Main providers/controllers.
- Main use cases.
- Edge cases.
- Future improvements.

### 14.3 File Documentation

For important files, create file documentation:

```text
docs/local/file_docs/lib_core_database_app_database.md
```

Each file doc should include:

- File path.
- Purpose.
- What it exports.
- Important classes/functions.
- How it connects to other files.
- Notes for future changes.

### 14.4 Code Comments

Each important source file should start with a short header comment:

```dart
/// Defines the encrypted Drift database for Basirah.
///
/// This file owns table registration and migration strategy. Feature code
/// should access data through DAOs/repositories instead of importing tables
/// directly into widgets.
```

Comment rule:

- Explain intent and architecture.
- Do not restate obvious code.

### 14.5 AI Handoff Notes

Maintain:

```text
docs/local/ai_handoff_notes.md
```

After each module, update it with:

- What was completed.
- What files were changed.
- What decisions were made.
- What remains.
- Known risks.
- Validation run.

This ensures work can continue even if an AI session ends.

---

## 15. Implementation Phases

## Phase 0: Confirm Scope and Initialize Flutter

Tasks:

- Create Flutter project if not already created.
- Configure package name/app name.
- Add `analysis_options.yaml`.
- Add base dependencies.
- Commit `pubspec.lock` for reproducible builds.
- Create project structure.
- Create initial documentation folders.

Deliverables:

- App runs with blank Basirah shell.
- Theme constants exist.
- Router exists.
- Documentation structure exists.

Validation:

- `flutter analyze`
- `flutter test`
- Run app on emulator/device.

---

## Phase 1: App Foundation and Theme

Tasks:

- Implement `BasirahApp`.
- Implement app theme.
- Implement reusable UI components:
  - cards.
  - buttons.
  - text fields.
  - bottom sheets.
  - empty states.
- Add route skeletons.
- Add onboarding skeleton.
- Add home skeleton.

Deliverables:

- Minimal app navigation works.
- Basirah theme visible.
- Home screen has placeholder 90-second button.

Validation:

- `flutter analyze`
- Widget test for app startup.

---

## Phase 2: Security and Encrypted Database Foundation

Tasks:

- Implement secure storage service.
- Generate database encryption key.
- Configure encrypted Drift database.
- Add base tables.
- Add explicit schema version.
- Add migration strategy.
- Add migration documentation template.
- Add database fixture strategy for future migration tests.
- Add DAOs.
- Add app settings storage.

Deliverables:

- Encrypted local DB opens.
- App settings can be saved/read.
- Initial schema version is documented.
- Migration strategy exists even for version 1.
- Basic database tests pass.

Validation:

- Database unit tests.
- Fresh database creation test.
- Initial migration strategy test.
- `flutter analyze`.

---

## Phase 3: Goals and Requirements

Tasks:

- Implement goal tables, DAO, repository, use cases.
- Implement requirement tables, DAO, repository, use cases.
- Implement goal list/detail/create/edit screens.
- Implement requirement tree/create/edit screens.
- Implement basic progress calculation.

Deliverables:

- User can create a goal.
- User can create nested requirements.
- User can view goal progress and requirement tree.

Validation:

- Unit tests for goal/requirement use cases.
- DAO tests for nested requirements.
- Widget tests for create goal form basics.

---

## Phase 4: Day Planning

Tasks:

- Implement day plan tables and DAOs.
- Implement day type selection.
- Implement selected day targets.
- Implement three commitments.
- Implement work entries.
- Implement end-of-day review.
- Implement local notifications for end-of-day reminder.

Deliverables:

- User can start a day.
- User can select goals/requirements.
- User can define three commitments.
- User can log work and complete end-of-day review.

Validation:

- Unit tests for day plan creation.
- Notification scheduling test where possible.
- Widget tests for day start flow.

---

## Phase 5: 90-Second Timer, Cravings, and Procrastination

Tasks:

- Implement timer session table.
- Implement grounding notes.
- Implement timer UI.
- Add vibration/haptics.
- Implement craving catalog/cycles/events.
- Implement procrastination catalog/cycles/events.
- Implement optional cycle groups.
- Link cycles and events to day/goal/requirement.
- Add quick event capture from timer.

Deliverables:

- User can start timer instantly.
- Timer runs for 90 seconds.
- Notes change every 15 seconds.
- User can record craving/procrastination details.
- User can track repeated events inside a craving/procrastination cycle.
- User can optionally group related cycles.
- Events attach to active day/goal/requirement.

Validation:

- Unit tests for timer controller.
- DAO tests for craving/procrastination cycles and events.
- DAO tests for optional cycle groups.
- Widget test for timer state transitions.

---

## Phase 6: Metrics and Pattern Detection

Tasks:

- Implement metrics DAO queries.
- Implement dashboard cards.
- Implement charts.
- Implement repeated craving/procrastination summaries.
- Implement cycle repetition metrics.
- Implement optional cycle group metrics.
- Implement goal risk/on-track indicator.
- Implement requirement resistance score.

Deliverables:

- Metrics dashboard works locally.
- User can view repeated patterns weekly/monthly/goal-based/requirement-based.
- User can see how many times cravings/procrastinations repeat inside cycles.

Validation:

- Unit tests for scoring functions.
- DAO tests for aggregation queries.
- DAO tests for cycle repetition queries.

---

## Phase 7: Reports Export

Tasks:

- Implement report DTOs.
- Implement Markdown renderer.
- Implement PDF renderer.
- Include rich text and images where possible.
- Implement report preview.
- Implement share/save flow.
- Add privacy warning.

Deliverables:

- User can export daily/weekly/monthly/custom reports.
- User can export goal and requirement reports.
- Reports include work, cravings, procrastination, lessons, and metrics.

Validation:

- Unit tests for Markdown generation.
- Golden/manual checks for PDF layout.
- Test export with images.

---

## Phase 8: Backup and Restore

Tasks:

- Implement encrypted local backup.
- Implement restore validation.
- Implement backup history.
- Implement optional Google Drive auth/upload.
- Implement scheduled backup reminder.

Deliverables:

- User can create encrypted backup.
- User can restore from encrypted backup.
- User can optionally upload encrypted backup to Google Drive.

Validation:

- Backup/restore integration test.
- Manual test with real backup file.
- Manual Google Drive test if credentials configured.

---

## Phase 9: Polish, Accessibility, and Security Hardening

Tasks:

- Improve animations.
- Add reduced motion setting.
- Add accessibility labels.
- Add app lock flow.
- Add privacy screen behavior.
- Improve empty states.
- Review all sensitive flows.
- Review permissions.

Deliverables:

- Smooth, minimal, elegant app experience.
- Privacy defaults are strong.
- App is comfortable for daily use.

Validation:

- Manual UX testing.
- Accessibility checks.
- `flutter analyze`.
- Full test suite.

---

## Phase 10: Final Documentation and Handoff

Tasks:

- Complete module docs.
- Complete file docs for important files.
- Update AI handoff notes.
- Document package choices.
- Document database schema.
- Document backup/restore process.
- Document how to build/run/test.

Deliverables:

- Developer can continue project later without guessing.
- Architecture and implementation decisions are documented.

---

## 16. MVP Scope

To avoid building too much at once, the first usable version should include:

1. Encrypted local database.
2. App foundation/theme/routing.
3. Goals.
4. Requirements with nesting.
5. Day planning with three commitments.
6. 90-second timer.
7. Craving logs with craving cycles.
8. Procrastination logs with procrastination cycles.
9. Optional basic cycle grouping.
10. Basic metrics, including cycle repetition counts.
11. Markdown export.
12. Manual encrypted local backup.

PDF export, Google Drive backup, advanced charts, advanced grouping, and very detailed scoring can come after MVP.

---

## 17. Non-MVP / Later Enhancements

Later features:

- Home screen quick action shortcut.
- Dark theme.
- Calendar heatmap.
- Advanced report templates.
- More advanced pattern detection.
- Passphrase rotation for backups.
- Full Google Drive sync-like backup management.
- Import Markdown reflections.
- Optional external AI prompt generator that produces a safe prompt from reports without calling AI itself.
- Wearable shortcut for starting timer.

---

## 18. Testing Strategy

### Unit tests

Test:

- Goal progress calculations.
- Requirement resistance score.
- Completion likelihood score.
- Database migration helper logic.
- Backup manifest compatibility logic.
- Timer state machine.
- Craving/procrastination cycle creation logic.
- Cycle repetition calculations.
- Report Markdown generation.
- Backup encryption/decryption logic.

### Database tests

Test:

- Fresh latest-schema database creation.
- Migrations from supported old schema versions.
- Backup restore from supported old backup versions.
- Goal/requirement relationships.
- Nested requirement queries.
- Craving/procrastination cycle-event relationships.
- Optional cycle group relationships.
- Metrics aggregations.
- Cycle repetition aggregations.
- Soft delete behavior.

### Widget tests

Test:

- App starts.
- Home renders timer button.
- Goal creation form.
- Day start flow.
- Timer screen transitions.

### Integration/manual tests

Test:

- Create goal -> create requirements -> start day -> log work -> log repeated craving cycle -> end day -> export report.
- Log repeated procrastination cycle for one requirement and verify metrics/report output.
- Backup -> delete local app data -> restore.
- Restore older backup -> migrate to latest schema -> verify data.
- App lock background/foreground behavior.

---

## 19. Risk Management

### Risk: App becomes too complex

Mitigation:

- Build MVP first.
- Use progressive forms.
- Keep home simple.
- Hide advanced fields under optional sections.

### Risk: Sensitive data exposure

Mitigation:

- Encrypt DB.
- App lock.
- No analytics.
- Encrypted backups.
- Export warning.

### Risk: Slow startup

Mitigation:

- Lazy metrics.
- Cache home summary.
- Avoid heavy initialization.

### Risk: Reports become huge

Mitigation:

- Let user choose detail level.
- Generate async.
- Support Markdown first.
- Add PDF later.

### Risk: Google Drive backup complexity

Mitigation:

- Implement local encrypted backup first.
- Add Drive as optional later.
- Keep backup file encrypted before upload.

### Risk: Database schema changes break old personal data

Mitigation:

- Use explicit schema versioning.
- Prefer additive migrations.
- Keep old enum values stable.
- Test migrations with old database fixtures.
- Keep backup format versioned separately from database schema version.
- Never drop or rewrite historical personal records casually.

### Risk: Dependency/package churn creates constant maintenance

Mitigation:

- Commit `pubspec.lock`.
- Use conservative package choices.
- Wrap critical packages behind app-owned services.
- Avoid unnecessary dependency upgrades during feature work.
- Review packages on a schedule instead of continuously chasing updates.
- Keep manual encrypted local backup working even if cloud packages change.

---

## 20. Development Rules for This Project

1. Privacy first.
2. Offline first.
3. Fast timer access always.
4. Minimal UI, no attention traps.
5. Every module documented.
6. Every important file documented.
7. Feature code should not bypass repositories/DAOs.
8. Reports and backups must treat data as sensitive.
9. Prefer simple rule-based insights before advanced intelligence.
10. Build module by module and validate each phase.
11. Treat the database as a lifetime personal archive.
12. Prefer additive, backward-compatible schema changes.
13. Do not upgrade critical packages without migration, backup, and restore validation.
14. Keep maintenance burden low so the app supports goals instead of becoming the goal.

---

## 21. Suggested First Build Order

The exact next steps should be:

1. Create Flutter project in `Basirah`.
2. Add dependencies.
3. Add `analysis_options.yaml`.
4. Add feature-first folder structure.
5. Implement theme and router.
6. Implement encrypted database bootstrap.
7. Implement goals module.
8. Implement requirements module.
9. Implement day planning module.
10. Implement 90-second timer module.

This order creates the foundation before feature complexity.

---

## 22. Definition of Done

A module is done only when:

- It works in the app.
- It stores data correctly.
- It handles empty/loading/error states.
- It is connected to the app navigation if user-facing.
- Basic tests are added where useful.
- Module documentation is created/updated.
- Important file documentation is created/updated.
- AI handoff notes are updated.

---

## 23. Final Product Direction

Basirah should become a private mirror for behavior.

It should help the user observe:

- Which goals matter.
- Which requirements create resistance.
- Which moments trigger cravings.
- Which environments lead to failure.
- Which interventions actually help.
- Which patterns have repeated for years.

The app should not try to solve everything automatically. Its main strength is helping the user collect accurate personal evidence, reflect calmly, and export structured reports for deeper analysis when needed.

The final product should feel like:

- A calm neuroscience notebook.
- A private behavioral debugger.
- A lightweight daily execution system.
- A secure personal growth archive.

**Basirah = See. Debug. Rewire.**

---

## 24. Day-to-Day Tasks (Habits) Extension & Start Day Wizard Refactoring

Implemented in July 2026.
*   **Goal Selection Refactoring**: Wizard flow updated to select Single Goal vs Multi Goal first, then drill down to choose Single Requirement vs Multi Requirements of that goal on page 2.
*   **Day-to-day Tasks (Habitual Tasks) Module**: Catalog templates and daily assignments tracking integrated.
*   **Evaluation & EOD review**: ChoiceChips for evaluation status (followed, partiallyFollowed, skipped, didNotFollow) with textual justifications.
*   **Reports Rollup**: Completion frequency listed on daily, date-range (weekly/monthly/yearly), and goal/requirement reports.

## 25. Summary of the Day Feature

Implemented in July 2026.
*   **Daily Summary**: Rich-text editing of daily summary using `BasirahRichTextEditor` prompted at the configured end-of-day time.
*   **Mandatory Prompting**: Check settings to evaluate if EOD has passed. Prompts user on the home screen whether they started a day or not.
*   **Summary-Only Days**: Support for writing summaries on unstarted days by implicitly starting/completing empty plans for that date.
*   **Reports Rollup**: Formats and renders decoded rich-text summaries in daily, date-range (weekly/monthly/yearly), goal, and requirement reports.

