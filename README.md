# Lab Final - Tasks Manager App

## Project Description
A simple Flutter app to manage a list of daily tasks. You can see all tasks, add a task, open its details, edit it, and delete it (with a confirmation dialog). The app has a Drawer menu with a dark mode switch.

## Technologies Used
- Flutter and Dart
- `http` - REST API requests
- `provider` (`ChangeNotifier`) - shared state
- `shared_preferences` - saving the theme mode on the device

## Data Option Selected
**Option A: REST API** using the public test API `https://jsonplaceholder.typicode.com/todos`.

| Operation | HTTP request |
|-----------|--------------|
| Create | `POST /todos` |
| Read (list) | `GET /todos?_limit=20` |
| Read (one) | `GET /todos/{id}` |
| Update | `PUT /todos/{id}` |
| Delete | `DELETE /todos/{id}` |

**Important note about JSONPlaceholder:** it accepts requests but does not really save changes, and every new item gets the same id (201). Because of this, the app gives each new task its own local id (starting from 1000) and keeps new tasks only in the app. The POST request is still sent. PUT and DELETE are sent only for the tasks that came from the server (ids 1-200).

## Project Structure
```
lib/
  models/task.dart                 Task model (fromJson / toJson)
  services/task_api_service.dart   All API calls
  providers/task_provider.dart     ChangeNotifier (tasks + theme)
  screens/                         List, Detail and Form screens
  main.dart
test/                              Unit and widget tests
```

## Installation and Setup
1. Install [Flutter](https://docs.flutter.dev/get-started/install).
2. Clone the repository and get the packages:
```bash
git clone https://github.com/albara931/lab-final-tasks.git
cd lab-final-tasks
flutter pub get
```

## How to Run the App
```bash
flutter run -d chrome
```
(You can also use `flutter run` with an Android emulator or a phone. An internet connection is needed for the API.)

## How to Run Tests
```bash
flutter test
```
The tests cover the `Task` model, the CRUD methods of `TaskProvider` (with a fake service, so no internet is needed), saving the theme setting, and the list screen states (loading, error with Retry, and empty).

## Screenshots
| List | Form | Detail |
|------|------|--------|
| ![List](screenshots/list.png) | ![Form](screenshots/form.png) | ![Detail](screenshots/detail.png) |

| Error state | Empty state | Dark mode |
|-------------|-------------|-----------|
| ![Error](screenshots/error.png) | ![Empty](screenshots/empty.png) | ![Dark](screenshots/dark.png) |

## Short Reflection
**What was hardest?** (write this in your own words - example below)
The hardest part was that JSONPlaceholder does not really save data. After adding a task, the server still returned id 201 for every task, so two new tasks had the same id and deleting one removed both. I fixed it by giving new tasks a unique local id and updating the list inside the provider.

**What would I improve?**
I would use a real backend (or Firebase) so the data is saved, add a description field and search, and write more widget tests for the form and detail screens.
