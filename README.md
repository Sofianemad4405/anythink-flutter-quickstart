# Pocket Notes · Flutter Quickstart for Anythink Cloud

A community Flutter example for Android and iOS using the [Anythink Cloud](https://anythink.cloud) REST API directly — no backend code, administrator credentials, or API keys required on the client.

## What this example demonstrates

- **Full user authentication flow** (`/auth/v1/register`, `/auth/v1/token`, `/auth/v1/refresh`, `/auth/v1/logout`).
- **Single-flight rotating JWT refresh tokens**: Anythink invalidates each refresh token on first use. Concurrent `401` responses share one in-flight refresh call and retry transparently with the new access token.
- **Secure token storage**: Access tokens stay in memory only; rotating refresh tokens are stored per project and API origin via `flutter_secure_storage` (`allowBackup="false"` on Android).
- **Server-enforced Row-Level Security (RLS)**: Notes are created and read via `/entities/notes/items` — visibility is enforced exclusively by Anythink on the server.
- **Regional endpoint support**: Works with default or regional Anythink API URLs (for example `https://api.uk01-lon.anythink.cloud`), configurable both via `--dart-define` and directly inside the app's connection settings.
- **Session & Security inspector**: View the signed-in user (`/users/me`), active project/region, and trigger a live single-use JWT refresh rotation from inside the app.

## Project structure

```text
lib/
├── anythink.dart              # REST client, models, single-flight JWT refresh
├── main.dart                  # Session restoration and app state orchestration
├── theme.dart                 # Material 3 warm editorial theme and palette
└── screens/
    ├── auth_screen.dart       # Sign in / Create account + server config bar
    └── notes_screen.dart      # Private notes feed, search, composer & session sheets
test/
├── anythink_test.dart         # Unit tests for token rotation, errors & regional URLs
└── notebook_test.dart         # Widget test covering sign-in, note creation, rotation & logout
tool/
└── live.dart                  # Two-user live E2E script verifying JWT refresh & RLS isolation
```

## Configure a free Anythink project

1. [Create a project](https://my.anythink.cloud/auth/register) and copy its **Project / Org ID** and **API URL** under **Technical Details**.
2. In **Settings → Data Model**, create a **private** entity named `notes` with **Row-Level Security** enabled before adding records. Add a required **Small text** field named `content` (room for 240 characters).
3. In **Settings → Roles and Permissions**, open **Standard User**, keep **API Access** enabled, and grant **Read** and **Create** on `notes`.
4. In **Settings → Users**, enable **Allow registrations** and set **Standard User** as the default role.

See [Anythink's first app guide](https://docs.anythink.cloud/get-started/first-app) and [authentication docs](https://docs.anythink.cloud/guides/authentication/sign-in) for full dashboard and endpoint details.

## Run

Requires Flutter with Dart `>=3.10.4` and an Android device/emulator or iOS simulator.

```sh
flutter pub get
flutter run
```

To prefill your project ID and regional API URL at launch:

```sh
flutter run \
  --dart-define=ANYTHINK_API_URL=https://api.uk01-lon.anythink.cloud \
  --dart-define=ANYTHINK_PROJECT_ID=12345678
```

You can also tap **Edit** on the connection bar on the sign-in screen to change the Project ID or API URL at runtime.

## Verify

Run static analysis and local unit + widget tests (mock HTTP client):

```sh
flutter analyze
flutter test
```

Run the live end-to-end verification against a disposable Anythink project (temporarily disable **Require email confirmation** in **Settings → Users** while running):

```sh
dart run tool/live.dart 12345678 https://api.uk01-lon.anythink.cloud
```

Each run registers two random users (`Alice` and `Bob`), signs both in, rotates both refresh tokens, creates one note per user, verifies Row-Level Security isolation in both directions, and signs both out. Re-enable email confirmation afterwards.
