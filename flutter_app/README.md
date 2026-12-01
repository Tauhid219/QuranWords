# QuranWords — Flutter app

Learn the words of the Quran with Bangla and English meanings. Works offline.

## How content reaches the app

1. Words are added in the admin panel (`backend/`, `/admin`).
2. **Publish** in the admin panel creates a numbered content version.
3. The app keeps content on the phone and, when online, checks
   `GET /api/v1/content/version`; if the server has a newer version it downloads
   `GET /api/v1/content` and saves it. The app always reads its local copy.
4. A fresh install shows the copy bundled at `assets/content/content.json`.
   Refresh it before a release with (from `backend/`):

   ```
   php artisan content:export
   ```

Learner progress is stored only on the phone (SQLite).

## Run (development)

Start the backend so the phone/emulator can reach it:

```
cd ../backend
php artisan serve --host 0.0.0.0 --port 8000
```

Then run the app:

```
# Android emulator (10.0.2.2 = your computer's localhost; this is the default)
flutter run

# Real phone on the same Wi-Fi: use your computer's LAN IP
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000
```

Debug builds allow plain `http://`; release builds need an `https://` server.

## Code layout

```
lib/
  main.dart, app.dart        app start, theme
  core/                      Bangla digits, Arabic normalisation, surah names, config, theme
  data/                      models, content repository (bundled / downloaded / API), progress (SQLite), settings
  state/providers.dart       Riverpod providers
  features/
    home/                    progress + group list
    group/                   words of a group, learn / quiz buttons
    learn/                   word card ("আবার শিখি" / "মনে আছে") + session queue
    quiz/                    multiple-choice quiz + question builder
    settings/                meaning language, sync, reset progress
  widgets/                   Arabic text, meaning, ayah card, chips, progress bar
```

## Tests

```
flutter analyze
flutter test
```
