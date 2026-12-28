# Salah Tracker

A cross-platform **Flutter** prayer, Qibla, and offline Quran companion app (Android, iOS, and Web) migrated from native Kotlin/Room and prepared for Google Play release.

![Salah Tracker Showcase](upwork_portfolio/00_salah_tracker_all_in_one.png)

## Highlights
- **Zero-API Astronomical Prayer Engine** — Pure-Dart calculation supporting 7 calculation authorities and Standard / Hanafi Asr timings.
- **Analog Prayer Dial & Live Countdown** — Salatuk-style `CustomPainter` analog clock with next-prayer countdown and Hijri date sync.
- **Qibla Compass Telemetry** — Magnetometer-driven Qibla radar with geolocation/geocoding city detection.
- **Insights & Qaza Ledger** — Donut analytics with automatic Qaza debt tracking for missed prayers.
- **Offline Dual-Script Quran** — Complete 6,236-verse offline Quran supporting Uthmani / Indo-Pak scripts with English & Urdu translations.
- **Authentication & Dual Storage** — Firebase Auth with Google Sign-In & Sign in with Apple, backed by SQLite (mobile) and `sqflite_common_ffi_web` (web).
- **Native Widget & Exact Adhan Alerts** — Android Home Widget integration and exact scheduled Adhan audio notifications.
- **CI/CD Ready** — Includes `codemagic.yaml` pipeline configuration for signed AAB builds.

## Portfolio Slides
| Cover & Hero | Prayer Dashboard & Engine |
| :---: | :---: |
| ![Cover](upwork_portfolio/01_cover_hero.png) | ![Prayer Dashboard](upwork_portfolio/02_prayer_dashboard_engine.png) |

| Qibla, Insights & Qaza | Quran, Auth & Settings |
| :---: | :---: |
| ![Qibla and Insights](upwork_portfolio/03_qibla_insights_qaza.png) | ![Quran and Auth](upwork_portfolio/04_quran_auth_settings.png) |

![Architecture & CI/CD](upwork_portfolio/05_architecture_cicd.png)

## Tech Stack
- **Framework:** Flutter / Dart (SDK `^3.5.0`) + legacy native Kotlin Android module (`app/`)
- **State & Storage:** Provider, SQLite (`sqflite` / `sqflite_common_ffi_web`), `shared_preferences`
- **Auth & Cloud:** Firebase Core & Auth, Google Sign-In, Sign in with Apple
- **Device Features:** `flutter_compass`, `geolocator`, `geocoding`, `home_widget`, `flutter_local_notifications`, `timezone`, `hijri`
- **CI/CD:** Codemagic (`codemagic.yaml`) & GitHub Actions

## Setup

```bash
cd flutter_app
flutter pub get
flutter run
```

> **Note:** Android signing keystores (`*.jks`, `keystore.properties`, `keystore.b64.txt`) and local Codemagic API trigger scripts are excluded via `.gitignore`. Provide your own signing configuration via Codemagic/CI environment variables or a local `keystore.properties` file.
