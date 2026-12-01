# QuranWords

Offline-first Android/iOS app for learning Quranic words (Bangla + English), with a
Laravel admin panel as the content source. Solo developer; their boss (Sabir sir)
reviews builds and gives corrections.

## Working with the user

- Reply in **Bengali**. Explain technical terms plainly (avoid unexplained jargon like "MVP").
- The user is a hafiz with honours in Quranic studies and verifies all Arabic, harakat and
  meanings. **Never silently change Arabic text or meanings** — propose changes separately
  and let the user decide. Content Claude fills in is a suggestion, marked as such.
- Commit/push only when asked. The GitHub repo is **public**: keep internal docs and secrets out.

## Layout

```
backend/      Laravel 13 + MariaDB (XAMPP, DB "quranwords"); admin panel at /admin
flutter_app/  Flutter app (package name quran_words; Riverpod, sqflite, http)
docs/         Boss's plan/word docs and docs/words/*.xlsx review sheets (all gitignored: internal)
releases/     Built APKs, named QuranWords-v<version>.apk (gitignored)
```

## Key decisions

- Admin panel uses the **AdminLTE 3.1.0** Blade template (assets in `backend/public/adminlte`,
  views in `backend/resources/views/admin`). **Filament was removed — do not reintroduce it.**
  Auth is Laravel's built-in session auth (no Breeze/Fortify).
- A "word" is a **lemma** (e.g. بِسْمِ is taught as اسْم). A word belongs to at most one group
  (`words.word_group_id` + `position`); groups and order are editable later.
- Content flow: admin marks words Published → **Publish** page creates a numbered
  `content_versions` snapshot → app calls `GET /api/v1/content/version` and, if newer,
  `GET /api/v1/content`, saves it on the phone and always reads locally. Learner progress
  stays on the phone (SQLite). No login.
- A fresh install uses the snapshot bundled at `flutter_app/assets/content/content.json`
  (refresh with `php artisan content:export` before a release build).
- App UI text is Bangla; meanings show Bangla (large) + English (small), switchable in settings.
  No timers, leaderboards or penalties (boss's "no pressure" philosophy).

## Things that must stay in sync

- **Snapshot JSON shape**: `backend/app/Services/ContentPublisher.php` ↔
  `flutter_app/lib/data/models.dart`. Bump `SCHEMA` / `supportedSchema` together on breaking changes.
- **Arabic normalisation** (strip harakat, unify alef): `backend/app/Support/Arabic.php` ↔
  `flutter_app/lib/core/arabic.dart`.

## Commands

Backend (run in `backend/`):
```
php -d extension=pdo_sqlite -d extension=sqlite3 vendor/bin/phpunit   # tests (XAMPP PHP lacks sqlite; `php artisan test` fails)
php artisan serve --host 0.0.0.0 --port 8000                         # so phones on Wi-Fi can reach it
php artisan words:import <file.xlsx> [--dry-run] [--publish]         # bulk import; drafts by default, all-or-nothing
php artisan content:export                                           # latest published version → app's bundled content.json
php artisan db:seed                                                  # admin user from ADMIN_* in .env
php artisan admin:create-user                                        # create user / reset password
```

Flutter (run in `flutter_app/`):
```
flutter analyze
flutter test
flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=http://<PC-LAN-IP>:8000
```
After a release build, bump `version:` in `pubspec.yaml` first (so it installs as an update) and copy
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` to `releases/QuranWords-v<version>.apk`.
Do not rename APKs via Gradle (breaks `flutter build`). First Gradle build takes ~25 min.

App icon (green + gold ring + كَلِمَات, same motif as the splash screen) is generated, not hand-drawn:
`flutter test tool/app_icon_test.dart --update-goldens`, then
`<flutter>/bin/cache/dart-sdk/bin/dart run flutter_launcher_icons`. Use Flutter's bundled Dart —
the system `dart` on PATH is older than the project's SDK constraint.

## Conventions / gotchas

- Blade: use `@php ... @endphp` blocks, not the short `@php(...)` form.
- Import rejects Arabic presentation-form letters (U+FB50–FEFF) and Persian ی/ک — common in text
  copied from the web; they look identical but break search and matching.
- Same-spelled words (e.g. مَا "what" / مَا "not") are separate words; the quiz never uses one's
  meaning as a wrong option for the other.

## Testing-only setup — change before Play Store

- `android/app/src/main/res/xml/network_security_config.xml` allows plain http to the dev PC's IP.
  Production needs an https server and this removed.
- `applicationId` is still `com.example.quran_words`; release is signed with the debug key.

## Not built yet

Word audio (normal + slow), Excel upload page in admin, flashcards / match pairs / streaks / badges,
Quran frequency and example ayahs for the first 100 words, auto-filling ayah text from a licensed source.
