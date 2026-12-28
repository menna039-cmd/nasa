# AstroDaily

Live version: https://astrodaily-a4c02a.web.app

Flutter app: NASA picture of the day, monthly archive and spaceflight news.
English (default) / Arabic, light / dark, Firebase Auth + Firestore.

## Features
- Picture or video of the day; videos (YouTube and MP4) play inside the app
- Full NASA explanation, monthly archive and date picker, zoomable HD viewer
- Space news with article details
- Favourite pictures and saved articles, stored per user
- Email and Google sign-in, email verification, password reset
- Settings: language, theme, image quality (High / Data saver), daily notification
- Shimmer loading, empty, error + retry and offline (cached) states

## Design
- Colors follow the Hubble palette: teal for oxygen, gold for sulphur, rust for hydrogen
- The ringed planet is drawn in real time by a fragment shader (`shaders/planet.frag`), with lighting, moving clouds and ring shadows
- One animated sky (`lib/core/space_scene.dart`) lives behind every page, and the planet flies between screens
- Phone and wide-screen layouts; animations follow the system "remove animations" setting
- Fonts: Alexandria and Readex Pro (Open Font License)

## Structure
`lib/features/<feature>/{data,domain,presentation}`, with shared code in `lib/core`. State management: Provider.

## Screenshots

| Welcome | Login | Today | Archive | News | Saved |
|---|---|---|---|---|---|
| <img src="screenshots/welcome.png" width="150"> | <img src="screenshots/login.png" width="150"> | <img src="screenshots/today.png" width="150"> | <img src="screenshots/archive.png" width="150"> | <img src="screenshots/news.png" width="150"> | <img src="screenshots/saved.png" width="150"> |

| Story | HD viewer | Video | Settings | Light theme |
|---|---|---|---|---|
| <img src="screenshots/explanation.png" width="150"> | <img src="screenshots/hd_viewer.png" width="150"> | <img src="screenshots/video.png" width="150"> | <img src="screenshots/settings.png" width="150"> | <img src="screenshots/settings_light.png" width="150"> |

## Run
This copy is already connected to Firebase, so with Flutter installed (Dart 3.14 or newer):

```
flutter pub get
flutter run
```

## Set up with your own Firebase project
1. Update Flutter (`flutter upgrade`, Dart 3.14 or newer).
2. In this folder run `setup.bat` (Windows) or `sh setup.sh`.
3. In the Firebase console create a project, then enable **Authentication** (Email/Password and Google) and **Firestore**.
4. `dart pub global activate flutterfire_cli` then `flutterfire configure` (creates `lib/firebase_options.dart`; this copy already has one).
5. Publish `firestore.rules` in Firestore > Rules.
6. For Google sign-in, add your SHA-1 and SHA-256 (`cd android` then `gradlew signingReport`) in Project settings, then run `flutterfire configure` again.
7. `flutter analyze`, `flutter test`, `flutter run`.

Release APK: `flutter build apk --release`.

## APIs (no key needed)
- NASA APOD: https://science.nasa.gov/wp-json/wp/v2/apod-basic
- Spaceflight News: https://api.spaceflightnewsapi.net/v4/articles/

The booklet lists `api.nasa.gov/planetary/apod`; NASA retired it on 1 December 2026.

## Daily notification
Send it from Firebase console > Messaging to the topic `daily_picture`.
