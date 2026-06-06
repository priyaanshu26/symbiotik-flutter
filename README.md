# 🚀 HireHub

> **A production-ready Flutter job-board application** consuming the [Arbeitnow API](https://www.arbeitnow.com/api/job-board-api), built to demonstrate Clean Architecture, GetX reactive state management, Dio networking, and polished Material 3 UI.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![GetX](https://img.shields.io/badge/State-GetX-8A2BE2)](https://pub.dev/packages/get)
[![Material 3](https://img.shields.io/badge/Design-Material%203-6200EE)](https://m3.material.io)

---

## 📋 Project Overview

HireHub is a fully reactive job discovery application. Users can:

- Browse live job listings from the Arbeitnow API
- Instantly search/filter by title, company, or location
- Bookmark jobs that survive app restarts (via GetStorage)
- Pull-to-refresh the listing
- View full job details with proper HTML description rendering
- Apply directly by opening the job URL in an external browser

---

## 🏛 Architecture

```
┌─────────────────────────────────────────────┐
│                  Presentation               │
│  GetX Views  ←→  GetX Controllers          │
│  (Obx widgets / GetView)                    │
└───────────────────────┬─────────────────────┘
                        │ calls
┌───────────────────────▼─────────────────────┐
│                 Domain / Data               │
│  JobRepository  ←  ApiService  ←  DioClient│
│  (parsing)         (HTTP)        (config)   │
└─────────────────────────────────────────────┘
                        │ throws
┌───────────────────────▼─────────────────────┐
│             NetworkExceptions (sealed)      │
│  NoInternet / Timeout / BadResponse / …    │
└─────────────────────────────────────────────┘
```

---

## 📁 Folder Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart        ← spacing, radii, API URLs, keys
│   ├── network/
│   │   ├── dio_client.dart           ← singleton Dio + interceptors
│   │   └── network_exceptions.dart  ← sealed exception hierarchy
│   ├── routes/
│   │   ├── app_routes.dart           ← route name constants
│   │   └── app_pages.dart            ← GetPage registry
│   └── theme/
│       └── app_theme.dart            ← Material 3 light + dark themes
│
├── data/
│   ├── models/
│   │   └── job_model.dart            ← immutable model, fromJson/toJson
│   ├── services/
│   │   └── api_service.dart          ← raw HTTP layer (Dio)
│   └── repositories/
│       └── job_repository.dart       ← parsing + data coordination
│
├── modules/
│   ├── dashboard/
│   │   ├── bindings/dashboard_binding.dart
│   │   ├── controllers/dashboard_controller.dart
│   │   ├── views/dashboard_view.dart
│   │   └── widgets/job_card.dart
│   └── job_detail/
│       ├── bindings/job_detail_binding.dart
│       ├── controllers/job_detail_controller.dart
│       ├── views/job_detail_view.dart
│       └── widgets/apply_button.dart
│
└── shared/
    └── widgets/
        ├── error_view.dart
        ├── loading_view.dart
        ├── empty_view.dart
        └── search_bar_widget.dart
```

---

## ⚡ State Management (GetX)

| Variable | Type | Purpose |
|---|---|---|
| `isLoading` | `RxBool` | Controls shimmer vs. list display |
| `hasError` | `RxBool` | Toggles error view |
| `errorMessage` | `RxString` | Human-readable error from `NetworkExceptions` |
| `searchQuery` | `RxString` | Debounced (350ms) search string |
| `jobs` | `RxList<JobModel>` | Raw API result |
| `filteredJobs` | `RxList<JobModel>` | Displayed subset after search filter |
| `bookmarks` | `RxSet<String>` | Set of bookmarked job slugs |

All UI rebuilds are driven by `Obx` — **zero `setState()`** anywhere in the codebase.

---

## 🌐 API Layer

**Endpoint:** `GET https://www.arbeitnow.com/api/job-board-api`

### Dio Configuration
| Setting | Value |
|---|---|
| `connectTimeout` | 15 000 ms |
| `receiveTimeout` | 20 000 ms |
| `sendTimeout` | 10 000 ms |
| Interceptors | Logging + Error mapping |

### Error Hierarchy (`NetworkExceptions` — sealed class)
```
NetworkExceptions
├── NoInternetException
├── TimeoutException
├── ConnectionException
├── BadRequestException
├── UnauthorizedException
├── ForbiddenException
├── NotFoundException
├── InternalServerException
├── ServiceUnavailableException
├── UnknownStatusException
├── RequestCancelledException
├── BadCertificateException
└── UnknownException
```

---

## 🗄 Repository Layer

`JobRepository` is the single gatekeeper between raw HTTP responses and the controller. It:

1. Calls `ApiService.fetchJobs()` → gets `Map<String, dynamic>`
2. Extracts the `data` array
3. Maps each item through `JobModel.fromJson()`
4. Returns a clean `List<JobModel>`

No UI, routing, or storage logic lives here.

---

## ✨ Features

| Feature | Implementation |
|---|---|
| Live search | `debounce()` on `RxString searchQuery` |
| Bookmark persistence | `GetStorage` keyed by job slug |
| Shimmer loading | `shimmer` package + shimmer skeleton matching card layout |
| Pull-to-refresh | `RefreshIndicator` → `controller.refreshJobs()` |
| HTML descriptions | `flutter_html` with custom `Style` map |
| URL launching | `url_launcher` with `LaunchMode.externalApplication` |
| Hero animations | `Hero` tag on `JobCard` → detail transition |
| Error recovery | Retry button → `controller.retry()` → `fetchJobs()` |
| Snackbar feedback | Bookmark added/removed, URL errors |

---

## 🛠 Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-org/hirehub.git
cd hirehub

# 2. Install dependencies
flutter pub get

# 3. Run on a connected device / emulator
flutter run

# 4. Build release APK
flutter build apk --release
```

### Requirements
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android SDK 21+ / iOS 12+

---

## 📦 Packages Used

| Package | Version | Purpose |
|---|---|---|
| `get` | ^4.6.6 | State management, routing, DI |
| `dio` | ^5.4.3+1 | HTTP client |
| `get_storage` | ^2.1.1 | Lightweight local storage |
| `flutter_html` | ^3.0.0-beta.2 | Render HTML job descriptions |
| `url_launcher` | ^6.2.6 | Open external job URLs |
| `shimmer` | ^3.0.0 | Skeleton loading effect |
| `google_fonts` | ^6.2.1 | Outfit typeface |

---

## 📸 Screenshots

| Dashboard | Job Detail | Bookmarks |
|---|---|---|
| *(shimmer → job cards → search)* | *(gradient appbar → HTML description → apply)* | *(badge counter + heart icons)* |

---

## 🌿 Git Workflow

### Branching Strategy

```
main
└── develop
    ├── feature/setup          → chore: initialize project
    ├── feature/network        → feat: Dio client + exceptions
    ├── feature/dashboard      → feat: controller + dashboard UI
    ├── feature/search         → feat: real-time search filtering
    ├── feature/bookmark       → feat: bookmark + GetStorage
    ├── feature/job-detail     → feat: detail screen + HTML
    ├── feature/error-handling → feat: error/retry/empty states
    └── feature/ui-polish      → style: Material 3 + responsive
```

### Commit History (Simulated)

```
chore: initialize flutter project and setup folder structure
feat: configure GetX routing and dependency injection
feat: create JobModel with JSON serialization
feat: implement Dio API service
feat: add repository layer for job fetching
feat: implement dashboard controller with reactive state management
feat: build dashboard UI and job listing cards
feat: implement real-time job search filtering
feat: add bookmark functionality with GetStorage persistence
feat: implement job detail screen
feat: integrate url_launcher for job applications
feat: add network error handling and retry mechanism
feat: add pull-to-refresh and empty-state views
style: improve Material 3 design and responsive layouts
refactor: extract reusable widgets and constants
docs: add comprehensive README documentation
```

---

## 🔮 Future Improvements

- [ ] Offline caching with Hive/Isar for full offline support
- [ ] Pagination / infinite scroll for large job lists
- [ ] Dedicated Bookmarks screen with category filtering
- [ ] Job share intent (share_plus)
- [ ] Push notifications for new job matches (Firebase Messaging)
- [ ] Unit + widget tests (mocktail for repository mocking)
- [ ] CI/CD with GitHub Actions + Fastlane
- [ ] Localization (flutter_localizations + arb files)

---

## 👤 Author

Built as a placement project demonstrating production Flutter architecture.

---

*Made with ❤️ and Flutter*
