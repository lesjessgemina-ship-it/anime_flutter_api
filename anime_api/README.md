# Anime Explorer — Flutter API Application

Group Members
- Lesmar Gemina
- Jessa Surigao
- Alexander Igot 
- Jowie Lara Zabate 

Project Overview
Anime Explorer is a Flutter mobile app that showcases integration with an Anime API backend. It demonstrates REST API consumption, token-based authentication, local persistence, and state management for browsing and curating anime content.

Key Features
- User Login: Token-based session handling with auto-login
- Anime Browsing: Fetch and display anime list from the Anime API
- Anime Details: View synopsis, genres, rating, and episodes
- Watchlist / Favorites: Save and manage favorite anime
- Dashboard: Home screen with search and category navigation

Technology Stack
- Framework: Flutter
- Language: Dart 3.10.7
- HTTP: `http` ^0.13.6
- Storage: `shared_preferences` ^2.0.15
- Design: Material Design 3

Project Structure (lib/)
- `main.dart` — App entry point & session check
- `screens/` — UI screens (`Login`, `Dashboard`, `Home`, `Details`, `Watchlist`)
- `services/` — `ApiService`, `AuthService`, `WatchlistService`
- `models/` — `Anime`, `Episode`, `User` models
- `widgets/` — Reusable UI components
- `utils/` — Theming and helper utilities

Installation & Setup
Prerequisites: Flutter SDK, Dart 3.10.7+, Android Studio or VS Code

Steps:
```bash
git clone <repository-url>
cd anime_api
flutter pub get
flutter run
```

How It Works
- Login: Users sign in and receive an auth token from the Anime API
- Token Storage: Token saved to `SharedPreferences` for persistent sessions
- Data Fetching: App uses `ApiService` to call anime endpoints and display results
- Watchlist: Favorites persisted locally via `WatchlistService`

API Integration
API: Project's Anime API backend (internal)
Common endpoints used (examples):
- `GET /animes` — fetch all anime
- `GET /animes/{id}` — fetch anime details
- `GET /animes/genre/{genre}` — fetch by genre
- `GET /search?query=` — search anime

Building for Release
```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## Demo

### Preview (GIF)

![Anime Explorer Demo](lib/Animeexplorer.gif)

Important Notes
- SSL certificate validation may be bypassed in development — remove this for production.
- The app uses the project's Anime API for content; no real transactions occur.
- Auth tokens and watchlist/favorites are stored locally; there is no remote shopping cart.

Resources
- Flutter: https://flutter.dev
- Dart: https://dart.dev
