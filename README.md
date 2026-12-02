# MyAnime – Anime App Using the Kitsu API

**Student Name:** Samah Ramadan Nagy  
**Course:** Mobile Application Development  
**Project:** Section 7 – Make MyAnime Real

## Project Overview

MyAnime is a Flutter application that uses the real Kitsu API to display anime information.

The application supports user authentication, anime browsing, search, pagination, and favourites. User accounts and favourite anime IDs are stored locally using SharedPreferences.

## Technologies Used

- Flutter and Dart
- Dio – API requests
- GoRouter – Navigation
- SharedPreferences – Local storage
- Kitsu API – Anime data

## Screenshots

Add actual screenshots captured from the running application.

| Login | Home | Search – No Results |
|---|---|---|
| ![Login](screenshots/login.png) | ![Home](screenshots/home.png) | ![Search](screenshots/search_no_results.png) |

| Upcoming Anime | Favourites | Empty Favourites |
|---|---|---|
| ![Upcoming](screenshots/upcoming.png) | ![Favourites](screenshots/favourites.png) | ![Empty](screenshots/favourites_empty.png) |

| Navigation Drawer | No Internet / Retry |
|---|---|
| ![Drawer](screenshots/drawer.png) | ![No Internet](screenshots/no_internet.png) |

## Demo Video

[Watch MyAnime Demo Video on Google Drive](https://drive.google.com/file/d/1szbwrTyysyb2KwHPh_QmS4c2rChJlUhh/view?usp=drivesdk)

## Main Features

### 1. Authentication
- Sign up with a username and password.
- Login and logout.
- Support multiple local user accounts.
- Save the login session using SharedPreferences.

### 2. Anime Browsing
- Fetch anime data from the Kitsu API.
- Display anime information in a grid.
- Handle missing data using fallback values.
- Support pagination with 20 anime per page.
- Refresh the anime list.

### 3. Search
- Search anime using the Kitsu API.
- Display matching results.
- Show a message when no results are found.
- Clear the search to return to the full anime list.

### 4. Favourites
- Add and remove anime from favourites.
- Save favourite anime IDs separately for each user.
- Display favourite anime on a dedicated page.
- Show an empty-state message when there are no favourites.

### 5. Error Handling
- Handle API and network errors.
- Display readable error messages.
- Provide a Retry option when loading fails.
- Use fallback values for missing anime information.

## Project Structure

```text
lib/
├── main.dart
├── router.dart
├── api_client.dart
├── api_exception.dart
├── anime.dart
├── anime_service.dart
├── auth_service.dart
├── favourites_service.dart
├── local_storage.dart
├── login_page.dart
├── home_page.dart
├── fav_page.dart
├── anime_card.dart
├── app_drawer.dart
└── message_view.dart
```

*Note: Update this structure if your actual project contains different files or folders.*

## A6 – Release Build

### What was missing?

The `INTERNET` permission was missing from:

`android/app/src/main/AndroidManifest.xml`

### Why did the debug build work?

The Flutter debug configuration includes the INTERNET permission through its debug manifest. Therefore, network requests could work in debug mode even though the permission was missing from the main manifest.

The release build does not include the debug-only manifest, so the permission must be declared in the main manifest.

### Solution

Add the following permission inside the `<manifest>` element and before `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Then build the release APK using:

```bash
flutter build apk --release
```

**Release APK location:**

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Part C – Spot the Problem

### Test 1: Navigation using context.go()

When navigating from Home to Favourites using `context.go("/fav")`, the Home page is removed from the current navigation stack.

When navigating back using `context.go("/home")`, a new Home page is created, so its `initState()` runs again.

The console should show:

```text
Home: initState
```

The new Home page loads the updated favourite IDs from SharedPreferences, so the heart reflects the latest state.

### Test 2: Navigation using context.push()

When using `context.push("/fav")`, the Favourites page is pushed on top of Home.

The Home page remains alive underneath it. When returning to Home, the same State object is reused, so `initState()` does not run again.

Therefore, Home may still display its old favourite IDs because its local state was not refreshed.

### 1. Why was the heart updated in Test 1?

Because `context.go()` navigated to a new Home page when returning. Its `initState()` ran again and loaded the updated favourite IDs from SharedPreferences.

### 2. Why was the heart still filled in Test 2?

Because `context.push()` kept the original Home page alive. Its local favourite IDs were not updated after removing the anime from Favourites.

No new `Home: initState` message should appear when returning to the existing Home page.

### 3. Which screen has the correct data?

The Favourites screen has the updated data because it loaded the latest favourite IDs.

The Home screen displays stale data because its local `_favIds` state was not refreshed.

### 4. How can Test 2 be fixed?

One possible solution is to wait for the pushed page to return, then reload the favourite IDs and update the UI using `setState()`.

For example:

```dart
await context.push('/fav');
await _reloadFavs();
```

This requires the Home page to have a reload method that fetches the latest IDs and updates its state.

The disadvantage is that every navigation path that can change favourites must remember to refresh the Home page. This can require passing callbacks between widgets and makes the code harder to maintain.

### 5. Would this solution work well with 10 screens?

It would become difficult to maintain.

If many screens display favourites, each screen would need to know when the data changes and refresh its local state. Missing one refresh could cause inconsistent UI.

A better solution is to use a shared state management approach so all screens can listen to the same favourite data and update automatically.

## How to Run the Project

Install the required packages:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Check the project for errors:

```bash
flutter analyze
```

Build the release APK:

```bash
flutter build apk --release
```

## Conclusion

This project demonstrates how to build a Flutter application connected to a real REST API, manage local user accounts and favourites, handle network errors, and understand navigation behavior and stale UI state.
