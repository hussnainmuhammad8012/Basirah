# Basirah (بصيرة)

**See. Debug. Rewire.**

Basirah is a privacy-oriented, local-first Flutter application concept for making behavior easier to observe and understand. It organizes personal reflection around urges, procrastination, goals, requirements, daily commitments, notes, and patterns over time.

Rather than treating productivity as a collection of disconnected to-do lists, Basirah is designed around a simple loop:

1. Notice an urge, delay, obstacle, or recurring pattern.
2. Record what happened and the context around it.
3. Connect the observation to goals and requirements.
4. Review patterns and make a deliberate adjustment.
5. Repeat, using evidence from one's own behavior.

## Product areas

The codebase is organized into feature modules for:

- Urge timer and craving logs
- Procrastination logs
- Goals and requirements
- Day planning and daily tasks
- Cycle groups and behavioral metrics
- Rich notes and reports
- Onboarding, settings, and backup/restore

The application is built with a modular Flutter architecture. The current implementation should be assessed from the source and tests; the presence of a feature module does not necessarily mean every planned workflow is complete.

## Privacy and local data

Basirah is designed for local-first use. Its dependency stack includes Drift/SQLite, SQLCipher support, Flutter Secure Storage, and local authentication. Actual protection depends on the implemented database initialization, key management, platform configuration, and backup behavior. Do not store real sensitive personal data in an unreviewed build.

No cloud synchronization or analytics service is configured in the listed application dependencies.

## Technology

- Flutter / Dart
- Riverpod
- GoRouter
- Drift and SQLite, with SQLCipher support
- Flutter Secure Storage and local authentication
- Freezed / JSON serialization and code generation
- Local notifications, charts, rich notes, and encrypted backup-related packages

## Getting started

Install Flutter, then run:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

Code generation is needed when generated Drift, Freezed, JSON serialization, or Riverpod files are affected.

## Project structure

- `lib/app/` — application bootstrap, navigation, and lifecycle
- `lib/core/` — shared infrastructure such as database, security, theme, notifications, and utilities
- `lib/features/` — feature-oriented modules
- `docs/basirah_complete_implementation_plan.md` — product and engineering plan
- `test/` — automated tests

## Status

Basirah is an actively developed personal project. This repository presents its product direction, architecture, and implementation structure; it should not be described as a finished or clinically validated behavioral-health product.
