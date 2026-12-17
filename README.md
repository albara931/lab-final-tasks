# Lab Final - Tasks Manager App

تطبيق Flutter لإدارة قائمة المهام اليومية باستخدام **REST API** وحزمة `provider` لإدارة الحالة و `shared_preferences` لحفظ إعدادات الثيم محلياً.

## Data Layer Option
* **Chosen Option:** Option A — **REST API** (`https://jsonplaceholder.typicode.com/todos`) using the `http` package.
* Supports full CRUD operations: `GET` (list & single item), `POST` (create), `PUT` (update), and `DELETE`.

## Features
* **Model & Service Layer:** Clean `Task` model with `fromJson` and `toJson`, and all API calls isolated inside `TaskApiService`.
* **UI States:** Handles Loading (`CircularProgressIndicator`), Error with **Retry** button, and Empty-state message.
* **Navigation:** `Drawer` menu with Theme toggle, plus `push`/`pop` navigation between List, Detail, and Form screens.
* **State Management:** `ChangeNotifier` (`TaskProvider`) keeps List, Detail, and Form synchronized.
* **Local Persistence:** Dark/Light theme preference is saved using `shared_preferences` wrapped in `try/catch`.

## How to Run the App
```bash
flutter pub get
flutter run -d chrome
