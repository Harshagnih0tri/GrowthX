# GrowthX

[![Live demo](https://img.shields.io/badge/demo-live-4CAF50?style=flat-square)](https://harshagnih0tri.github.io/GrowthX/?demo=1)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/state-Riverpod-1B2A4A?style=flat-square)](https://riverpod.dev)
[![Backend](https://img.shields.io/badge/backend-FastAPI-009688?style=flat-square&logo=fastapi&logoColor=white)](https://github.com/Harshagnih0tri/growthx-backend)

A full-stack personal growth and habit-tracking app. This is the Flutter frontend — a habit tracker, study/gym/water/weight logger, analytics dashboard, and an AI assistant, all backed by a FastAPI + PostgreSQL API.

**[Try the demo](https://harshagnih0tri.github.io/GrowthX/?demo=1)**, no sign-up needed. The first load can take a minute, because the free server sleeps when idle.

![Dashboard](docs/dashboard.jpg)

![AI assistant answering from an uploaded plan](docs/assistant.jpg)

**Backend repo:** https://github.com/Harshagnih0tri/growthx-backend

## Features

- Habit tracking with daily/weekly/custom frequency and streaks
- Study session logging
- Gym workout tracking with a 7-day streak view
- Water intake tracking against a daily goal
- Weight tracking with history
- Per-feature analytics plus an overall dashboard
- AI assistant (Groq-powered chat) that can answer questions using documents you upload (RAG)
- JWT-based authentication (register/login, persisted securely on-device)

## Tech stack

- **Flutter** (Dart) — targets web and mobile from one codebase
- **Riverpod** for state management
- **Dio** for networking, with an auth interceptor that attaches the JWT to every request
- **flutter_secure_storage** for token persistence
- **fl_chart** for analytics charts
- **file_picker** for document upload (AI assistant / RAG)

## Architecture

Feature-based Clean Architecture — each feature owns its own data, domain, and presentation layers:

```
lib/
  core/         # theme, network client + interceptors, router, shared state
  features/
    <feature>/
      data/         # repositories + Riverpod notifiers (talk to the API)
      domain/       # models
      presentation/ # screens + widgets
  shared/       # widgets reused across features
```

State flows one way: a screen watches a Riverpod provider → the notifier calls a repository → the repository calls the FastAPI backend through a shared `Dio` client (`core/network/api_client.dart`) that auto-attaches the stored JWT.

## Running locally

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Point the app at a backend in `lib/core/network/api_constants.dart` — it ships pointed at the live Render backend by default; swap the commented-out lines in that file for `localhost`/an emulator address to develop against a local backend instead.
3. Run it:
   ```bash
   flutter run -d chrome   # or any connected device
   ```

## Deployment

Every push to `main` runs the tests, builds the web app and publishes it to GitHub Pages (see `.github/workflows/web.yml`). The API is deployed separately on Render: [growthx-backend](https://github.com/Harshagnih0tri/growthx-backend).
