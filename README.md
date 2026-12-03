# corn_farm

Corn farm management dashboard and mobile app.

## MVC layout

The Flutter app is organized into Model, View, and Controller layers:

```text
lib/
├── controllers/       # UI actions and coordination with the API service
│   ├── auth_controller.dart
│   └── farm_controller.dart
├── models/            # Domain and API response models
│   └── models.dart
├── services/          # HTTP access to the PHP API
│   └── api_service.dart
├── views/             # Flutter screens and widgets
├── config.dart        # App and service configuration
└── main.dart          # App startup and theme
```

Views call controllers for authentication and farm-data operations. Controllers
use the API service, and the service converts server responses into models.
When adding a feature, put its data types in `models/`, its app actions in a
controller, and its Flutter UI in `views/`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Authentication

Email/password registration and login use the PHP API and store password hashes
in MySQL. The API returns a signed JWT, which the app keeps for subsequent API
requests. Configure the PHP server's `JWT_SECRET` environment variable with a
long random value before exposing it publicly.

## Deploy the web dashboard

The `Deploy Flutter web to GitHub Pages` workflow builds and publishes the web
app when changes are pushed to `main` (or when started manually). Before the
first run:

1. Deploy the PHP API to a public HTTPS server.
2. In the GitHub repository, add an Actions variable named `API_URL` under
   **Settings → Secrets and variables → Actions → Variables**. Set it to the
   API base URL, such as `https://example.com/corn-farm/api` (without a trailing
   slash). This URL is included in the public web build, so it must not contain
   credentials or secrets.
3. Under **Settings → Pages**, set the build and deployment source to **GitHub
   Actions**.
4. Push to `main` or run the workflow from the **Actions** tab.

The project site is published at `https://<owner>.github.io/<repository>/`.
Configure the PHP API's CORS policy to allow that origin.
