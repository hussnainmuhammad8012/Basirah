# Basirah (بصيرة)

**See. Debug. Rewire.**

A private, offline-first Flutter app for observing urges, procrastination,
goals, requirements, and daily execution patterns, so patterns can be
debugged and behavior rewired over time.

Basirah is not a productivity or social app. It stores all data locally in
an encrypted database, has no analytics, no cloud sync by default, and no
in-app AI. See `docs/basirah_complete_implementation_plan.md` for the full
product and engineering plan.

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

Code generation (`build_runner`) is required after pulling changes that
touch Drift tables, Freezed entities, or Riverpod code-gen providers.

## Project layout

- `lib/app/` — app shell, router, lifecycle.
- `lib/core/` — theme, database, security, shared widgets/utilities.
- `lib/features/` — one folder per feature module (domain/data/presentation).
- `docs/basirah_complete_implementation_plan.md` — the authoritative plan.
- `docs/local/` — module docs, file docs, and AI handoff notes (local only,
  not required on GitHub; see `.gitignore`).
- `test/` — unit, widget, database, and integration tests.

## Current status

See `docs/local/ai_handoff_notes.md` for exactly what has been implemented,
what decisions were made, and what remains — this is the fastest way to
resume work in a new session.
