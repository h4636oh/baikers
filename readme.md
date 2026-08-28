# Baikers

Group riding navigation and tracking app for motorcycle riders.

## Stack

- **Mobile:** Flutter (Android 8.0+), MapLibre + OpenFreeMap, Riverpod, Drift, Google Sign-In
- **Backend:** FastAPI, PostgreSQL/PostGIS, Redis, OSRM

## Quick Start

### Backend

```bash
cd infra
docker compose up -d postgres redis
cd ../backend
pip install -r requirements.txt
export DATABASE_URL=postgresql+asyncpg://baikers:baikers@localhost:5432/baikers
export REDIS_URL=redis://localhost:6379/0
export GOOGLE_CLIENT_ID=<your-google-oauth-client-id>
uvicorn app.main:app --reload
```

### OSRM (optional, for routing)

See [infra/osrm/README.md](infra/osrm/README.md).

### Mobile

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Configure Google Sign-In in Google Cloud Console with your Android SHA-1 fingerprint.

## Features

- Google OAuth authentication
- Create/join ride sessions with 6-digit codes
- Real-time location tracking via WebSockets
- Offline location buffering (50 pings)
- Leader-only route planning (OSRM)
- Offline navigation with cached routes and TTS
- 6 quick-action alert buttons (64dp touch targets)
- High-contrast dark mode, wake lock during rides

## Documentation

- [SRS](docs/SRS.md)
