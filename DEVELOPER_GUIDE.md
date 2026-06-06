# HireHub — Complete Developer Explanation Guide

> **Who is this for?** You already know programming (Java, Python, JavaScript, etc.).
> You're new to Flutter/Dart. This guide explains every concept, every file, and every
> widget used in this project — from zero Flutter knowledge to full understanding.

---

## 📑 Table of Contents

1. [Flutter Fundamentals (Before You Read Code)](#1-flutter-fundamentals)
2. [Dart Language Specifics Used in This Project](#2-dart-language-specifics)
3. [Project Architecture — Why It's Structured This Way](#3-project-architecture)
4. [File-by-File Deep Dive](#4-file-by-file-deep-dive)
   - [pubspec.yaml](#41-pubspecyaml)
   - [main.dart](#42-maindart)
   - [core/constants/app_constants.dart](#43-coreconstantsapp_constantsdart)
   - [core/theme/app_theme.dart](#44-corethemeapp_themedart)
   - [core/network/dio_client.dart](#45-corenetworkdio_clientdart)
   - [core/network/network_exceptions.dart](#46-corenetworknetwork_exceptionsdart)
   - [core/routes/app_routes.dart](#47-coreroutesapp_routesdart)
   - [core/routes/app_pages.dart](#48-coreroutesapp_pagesdart)
   - [data/models/job_model.dart](#49-datamodelsjob_modeldart)
   - [data/services/api_service.dart](#410-dataservicesapi_servicedart)
   - [data/repositories/job_repository.dart](#411-datarepositoriesjob_repositorydart)
   - [modules/dashboard/bindings/dashboard_binding.dart](#412-modulesdashboardbindingsdashboard_bindingdart)
   - [modules/dashboard/controllers/dashboard_controller.dart](#413-modulesdashboardcontrollersdashboard_controllerdart)
   - [modules/dashboard/views/dashboard_view.dart](#414-modulesdashboardviewsdashboard_viewdart)
   - [modules/dashboard/widgets/job_card.dart](#415-modulesdashboardwidgetsjob_carddart)
   - [modules/job_detail/bindings/job_detail_binding.dart](#416-modulesjob_detailbindingsjob_detail_bindingdart)
   - [modules/job_detail/controllers/job_detail_controller.dart](#417-modulesjob_detailcontrollersjob_detail_controllerdart)
   - [modules/job_detail/views/job_detail_view.dart](#418-modulesjob_detailviewsjob_detail_viewdart)
   - [modules/job_detail/widgets/apply_button.dart](#419-modulesjob_detailwidgetsapply_buttondart)
   - [shared/widgets/error_view.dart](#420-sharedwidgetserror_viewdart)
   - [shared/widgets/loading_view.dart](#421-sharedwidgetsloading_viewdart)
   - [shared/widgets/empty_view.dart](#422-sharedwidgetsempty_viewdart)
   - [shared/widgets/search_bar_widget.dart](#423-sharedwidgetssearch_bar_widgetdart)
5. [How Data Flows Through the App](#5-how-data-flows-through-the-app)
6. [GetX Concepts Explained](#6-getx-concepts-explained)
7. [Widgets Reference — Every Flutter Widget Used](#7-widgets-reference)
8. [Common Patterns & Why We Use Them](#8-common-patterns--why-we-use-them)

---

## 1. Flutter Fundamentals

### What is Flutter?
Flutter is a UI toolkit from Google. You write **one codebase in Dart** and it compiles to Android, iOS, Web, and Desktop apps. Think of it like React Native, but instead of using native OS widgets, Flutter draws everything itself on a canvas — pixel by pixel. This means perfect consistency across platforms.

### What is a Widget?
In Flutter, **everything is a Widget**. A Widget is just a Dart class that describes a piece of UI. Think of widgets like React components or Android Views — but every single thing is a widget:
- A button → `ElevatedButton` widget
- A padding gap → `SizedBox` widget
- The entire screen → `Scaffold` widget
- Even invisible things like alignment → `Center`, `Align` widgets

### Two Types of Widgets

| Type | Class | Has State? | Analogy |
|---|---|---|---|
| Stateless | `StatelessWidget` | ❌ Never changes after build | A static HTML div |
| Stateful | `StatefulWidget` | ✅ Can rebuild itself | A React class component |

> **Important for this project:** We **never** use `StatefulWidget` or `setState()`. GetX handles all state changes reactively, eliminating the need for them entirely.

### The Widget Tree
Widgets are nested inside each other forming a **tree**. The root is `MaterialApp`, and everything else is a child/grandchild of it.

```
GetMaterialApp
└── Scaffold
    ├── AppBar
    │   └── Text ("HireHub")
    └── Body
        └── ListView
            ├── JobCard
            ├── JobCard
            └── JobCard
```

### build() Method
Every widget has a `build()` method. Flutter calls this method to get the widget's UI description. When state changes, Flutter calls `build()` again and diffs the result (like React's virtual DOM) to update only what changed.

### context (BuildContext)
`BuildContext` is Flutter's way of knowing **where in the widget tree** a widget lives. It's passed to `build()` automatically. You use it to:
- Get the current theme: `Theme.of(context)`
- Get screen size: `MediaQuery.of(context)`
- Navigate (in classic Flutter): `Navigator.of(context).push(...)`

---

## 2. Dart Language Specifics

### async / await
Dart is single-threaded like JavaScript. `async/await` is used for non-blocking operations (network calls, file I/O). Works exactly like JavaScript's async/await.

```dart
Future<void> fetchJobs() async {
  // await pauses here but doesn't block the UI thread
  final result = await _jobRepository.getJobs();
}
```

### `?.` (Null-safe operator)
Dart is null-safe. `?.` safely accesses a property only if the object isn't null.
```dart
textTheme.bodyMedium?.copyWith(color: Colors.red)
// If bodyMedium is null → returns null (doesn't crash)
```

### `??` (Null coalescing)
Returns the right side if the left is null:
```dart
json['title'] as String? ?? 'Untitled'
// If json['title'] is null → use 'Untitled'
```

### `=>` (Arrow function)
Shorthand for single-expression functions:
```dart
bool isBookmarked(String slug) => bookmarks.contains(slug);
// Same as:
bool isBookmarked(String slug) { return bookmarks.contains(slug); }
```

### `abstract class` with `._()` private constructor
Used to prevent instantiation — like a utility class in Java:
```dart
abstract class AppConstants {
  AppConstants._(); // No one can create AppConstants()
  static const String baseUrl = '...'; // Access as AppConstants.baseUrl
}
```

### `sealed class` (Dart 3+)
A sealed class is like an `enum` but each variant can carry different data. The compiler knows all possible subtypes, enabling exhaustive pattern matching. Used for our `NetworkExceptions`.

### `final class`
A class that cannot be extended or implemented. Used for concrete exception types to prevent unintended inheritance.

### `@immutable`
An annotation that tells the compiler "all fields in this class must be final". Used on `JobModel` to ensure it never accidentally gets modified.

---

## 3. Project Architecture

### Clean Architecture (Simplified)
Think of it as **layers of an onion**, where inner layers don't know about outer layers:

```
┌────────────────────────────────────────┐
│  PRESENTATION (Views + Controllers)   │  ← Knows about Domain
├────────────────────────────────────────┤
│  DOMAIN (Repository interfaces)       │  ← Knows nothing about UI
├────────────────────────────────────────┤
│  DATA (Models + Services + Repos)     │  ← Knows nothing about UI
└────────────────────────────────────────┘
```

**Why?** If tomorrow you change from Dio to http package, you only change `ApiService`. The controller and UI don't need to change at all.

### Why GetX (Not setState, Provider, or Bloc)?
- **setState()** → rebuilds the entire widget subtree. Inefficient and mixes UI with logic.
- **Provider** → requires `ChangeNotifier` + `notifyListeners()`. More boilerplate.
- **Bloc** → powerful but very verbose (Events, States, Blocs, separate files).
- **GetX** → reactive variables (`.obs`), dependency injection, routing — all in one package. Much less boilerplate.

### Repository Pattern
```
UI (DashboardView)
    ↓ calls method
Controller (DashboardController)
    ↓ calls method
Repository (JobRepository)       ← boundary between UI world and data world
    ↓ calls method
ApiService (HTTP layer)
    ↓ makes HTTP request
API (arbeitnow.com)
```

Each layer only talks to the one directly below it. The UI never directly calls the API.

---

## 4. File-by-File Deep Dive

---

### 4.1 `pubspec.yaml`

This is Flutter's package manifest — equivalent to `package.json` in Node.js or `build.gradle` in Android.

**Key sections:**
- `name: hirehub` → the package name used in imports
- `sdk: '>=3.0.0 <4.0.0'` → we require Dart 3 (for sealed classes)
- `dependencies:` → packages the app needs to run
- `dev_dependencies:` → packages only needed during development (linting, testing)
- `flutter: uses-material-design: true` → enables Material icons

**Packages we use and why:**

| Package | What it does | Alternative analogy |
|---|---|---|
| `get` | State management + routing + DI | Redux + React Router + a DI container |
| `dio` | HTTP client with interceptors | Axios in JavaScript |
| `get_storage` | Fast key-value local storage | localStorage in browser |
| `flutter_html` | Renders HTML strings as Flutter widgets | `dangerouslySetInnerHTML` in React, but safe |
| `url_launcher` | Opens URLs in external browser | `window.open()` in JavaScript |
| `shimmer` | Animated skeleton loading effect | CSS skeleton loaders |
| `google_fonts` | Loads Google Fonts at runtime | Google Fonts `<link>` in HTML |

---

### 4.2 `lib/main.dart`

This is the **entry point** of the Flutter app — like `public static void main()` in Java.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const HireHubApp());
}
```

**Line by line:**

- `Future<void> main() async` → main is async because we need to `await` storage init before starting the app.
- `WidgetsFlutterBinding.ensureInitialized()` → Flutter needs this when you do async work in `main()` before `runApp()`. It initializes the Flutter engine binding so plugins can work. Think of it as "boot up Flutter's internals first."
- `await GetStorage.init()` → GetStorage (our bookmark storage) reads from disk. We must initialize it before any code tries to read/write bookmarks. If we skip this, bookmarks won't load.
- `runApp(const HireHubApp())` → Hands the root widget to Flutter. Flutter takes over from here and keeps calling `build()` throughout the app's life.

```dart
class HireHubApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HireHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.dashboard,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
```

- `GetMaterialApp` → This is GetX's replacement for Flutter's `MaterialApp`. It adds GetX's routing, dependency injection, and snackbar system on top of `MaterialApp`.
- `title` → The name shown in the app switcher (recent apps).
- `debugShowCheckedModeBanner: false` → Removes the red "DEBUG" banner in the top right corner.
- `theme: AppTheme.lightTheme` → The light mode theme. Every widget in the app automatically inherits these styles.
- `darkTheme: AppTheme.darkTheme` → The dark mode theme.
- `themeMode: ThemeMode.system` → Automatically switch between light/dark based on the device's system setting.
- `initialRoute: AppRoutes.dashboard` → The first screen to show. `AppRoutes.dashboard` is just the string `'/'`.
- `getPages: AppPages.routes` → The full list of screens and their routes, like a routing table.
- `defaultTransition: Transition.cupertino` → Page transition animation style. Cupertino is the iOS-style slide-from-right animation.
- `transitionDuration` → How long the animation takes.

---

### 4.3 `lib/core/constants/app_constants.dart`

A **constants file** — one place to store all "magic numbers" so they're not scattered across the codebase.

```dart
abstract class AppConstants {
  AppConstants._(); // Private constructor = can't instantiate
  static const String baseUrl = 'https://www.arbeitnow.com';
  static const double spacing16 = 16.0;
  static const double radiusLarge = 16.0;
  static const String bookmarksKey = 'hirehub_bookmarks';
}
```

**Why this matters:**
- Without constants: `EdgeInsets.all(16)` appears in 50 places. Designer says "make all padding 20". You change 50 files.
- With constants: `EdgeInsets.all(AppConstants.spacing16)` in 50 places. Change `spacing16 = 20.0` in one place. Done.
- `static const` → the value is computed at compile time and shared across all uses (no runtime cost).

---

### 4.4 `lib/core/theme/app_theme.dart`

Defines the entire visual design system of the app in one place. Every color, font, button style, card style, and input style is configured here.

**Material 3 and ColorScheme.fromSeed:**
Material 3 (Google's latest design system) uses a "seed color" concept. You give it one color (your brand color), and it automatically generates a full harmonious palette — primary, secondary, tertiary, error, container colors, etc. You never hardcode colors elsewhere in the app.

```dart
final colorScheme = ColorScheme.fromSeed(
  seedColor: Color(0xFF5C6BC0), // Our indigo brand color
  brightness: Brightness.light,
);
```

From this one color, Flutter generates ~20 coordinated colors for the theme.

**ThemeData:**
The central object containing all style definitions. When you say `Theme.of(context).colorScheme.primary` anywhere in the app, it reads from this object.

**CardThemeData:**
Configures ALL `Card` widgets in the app globally. No need to repeat card styling on each card.
```dart
CardThemeData(
  elevation: 2,          // Drop shadow depth
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16), // Rounded corners
  ),
  clipBehavior: Clip.antiAlias, // Content doesn't overflow rounded corners
)
```

**InputDecorationTheme:**
Configures all `TextField` widgets globally. `filled: true` gives the search bar a background color. The `focusedBorder` shows a colored outline when the user taps the field.

**AppBarTheme:**
`scrolledUnderElevation: 1` → adds a subtle shadow when content scrolls beneath the app bar. This is the Material 3 behavior for indicating depth.

**GoogleFonts.outfitTextTheme():**
Loads the "Outfit" font from Google Fonts and applies it to all text in the app. `base.apply(bodyColor: ..., displayColor: ...)` tints the entire text theme with the scheme's on-surface color, so text is always readable whether in light or dark mode.

---

### 4.5 `lib/core/network/dio_client.dart`

**Dio** is Flutter's most popular HTTP client. Think of it like Axios — it wraps the raw HTTP calls and adds features like interceptors, automatic JSON decoding, and timeout handling.

**Singleton Pattern:**
```dart
static final DioClient _instance = DioClient._();
static DioClient get instance => _instance;
```
This ensures only ONE `Dio` instance ever exists in the app. Creating a new Dio for each request would be wasteful and wouldn't share configuration. This is the same pattern as Android's `Retrofit` singleton or JavaScript's `axios` default instance.

**BaseOptions:**
```dart
BaseOptions(
  baseUrl: 'https://www.arbeitnow.com',
  connectTimeout: Duration(milliseconds: 15000),
  receiveTimeout: Duration(milliseconds: 20000),
  sendTimeout:    Duration(milliseconds: 10000),
  headers: {'Accept': 'application/json'},
  responseType: ResponseType.json,
)
```
- `baseUrl` → All requests automatically get this prepended. `dio.get('/api/job-board-api')` becomes a full URL automatically.
- `connectTimeout` → Max time to establish TCP connection to server.
- `receiveTimeout` → Max time to download the response body after connecting.
- `sendTimeout` → Max time to upload request body (important for POST with large data).
- `responseType: ResponseType.json` → Dio auto-parses the JSON response into a `Map`.

**Interceptors:**
Interceptors are middleware that runs on every request/response/error — exactly like Express.js middleware or Retrofit's `OkHttpInterceptor`.

`_LoggingInterceptor` → Prints request/response info to the debug console. Called `handler.next(...)` to pass the request/response down the chain.

`_ErrorInterceptor` → Catches every Dio error and converts it to our typed `NetworkExceptions`. This means no raw `DioException` ever escapes to the controller — only clean, human-readable error types.

---

### 4.6 `lib/core/network/network_exceptions.dart`

**The Problem it Solves:**
Without this file, your controller would look like:
```dart
catch (e) {
  if (e is DioException) {
    if (e.type == DioExceptionType.connectionTimeout) {
      errorMessage.value = 'Timeout...';
    } else if (e.error is SocketException) {
      errorMessage.value = 'No internet...';
    } // ... 10 more conditions
  }
}
```
This logic would be duplicated every time you catch an error. Messy.

**The Solution — Sealed Class:**
```dart
sealed class NetworkExceptions implements Exception {
  const NetworkExceptions(this.message);
  final String message;
}
```
A `sealed class` is a class where the compiler knows **all possible subtypes at compile time**. It's like an `enum`, but each subtype can carry different data and methods.

`factory NetworkExceptions.fromDioException(error)` → A factory constructor that takes a raw `DioException` and returns the correct typed subtype:
```
DioExceptionType.connectionTimeout → TimeoutException
SocketException                    → NoInternetException
HTTP 404                           → NotFoundException
HTTP 500                           → InternalServerException
```

Now the controller simply does:
```dart
} catch (e) {
  errorMessage.value = e.toString(); // Already human-readable!
}
```

Because `toString()` is overridden on the base class to return `message`, and every subclass has a friendly message baked in.

**`final class`** → These concrete subtypes are `final` — they can't be extended further, making the hierarchy clean and closed.

---

### 4.7 `lib/core/routes/app_routes.dart`

```dart
abstract class AppRoutes {
  AppRoutes._();
  static const String dashboard = '/';
  static const String jobDetail = '/job-detail';
}
```

Just a collection of route name strings. The reason we don't hardcode `'/'` and `'/job-detail'` directly is the same reason we use `AppConstants` for spacing — if a route name changes, you change it in one place, not everywhere.

---

### 4.8 `lib/core/routes/app_pages.dart`

This is the **routing table** of the entire app. Think of it like Express.js route configuration:

```dart
GetPage(
  name: AppRoutes.dashboard,    // When user navigates to '/'
  page: () => const DashboardView(),   // Show this widget
  binding: DashboardBinding(),  // And inject these dependencies first
  transition: Transition.fadeIn,
)
```

**Why `page: () => const DashboardView()` uses a lambda?**
GetX creates the view lazily — only when you actually navigate to that route. The `() =>` means "here's a factory, create it when needed", not "create it right now when the app starts."

**`binding: DashboardBinding()`** → Before the view is shown, GetX calls this binding to set up all the dependencies (ApiService, JobRepository, DashboardController). The view gets a ready-to-use controller automatically.

---

### 4.9 `lib/data/models/job_model.dart`

The **data model** for a job listing. This is the Dart equivalent of a Java POJO (Plain Old Java Object) or a TypeScript interface + class.

**`@immutable`** → This annotation (from `flutter/foundation.dart`) marks the class as immutable. All fields are `final`, meaning once a `JobModel` is created, its values can never change. This is a best practice — it prevents bugs where data is accidentally mutated in different parts of the app.

**`factory JobModel.fromJson(Map<String, dynamic> json)`:**
The word `factory` means this constructor can return different things or do work before creating the object. Here it reads from the raw JSON map:
```dart
factory JobModel.fromJson(Map<String, dynamic> json) {
  return JobModel(
    title: json['title'] as String? ?? 'Untitled',
    // json['title'] could be null if the API doesn't send it
    // 'as String?' means "cast to String or null"
    // '?? Untitled' means "use 'Untitled' if it's null"
  );
}
```

**`as String?`** — Why not just `json['title']`?
The raw JSON gives us `dynamic` (unknown type). We explicitly cast to `String?` to tell Dart what we expect. If the cast fails, we'd get a clear error rather than a cryptic crash somewhere else.

**`_parseStringList(dynamic value)`:**
The `tags` and `job_types` fields in the API can be null, an empty list, or a populated list. This helper handles all cases safely:
```dart
static List<String> _parseStringList(dynamic value) {
  if (value == null) return const []; // null → empty list
  if (value is List) {
    return value.whereType<String>().toList();
    // .whereType<String>() filters out any non-String items (defensive)
  }
  return const [];
}
```

**`copyWith()`:**
A pattern from functional programming. Since the model is immutable, you can't modify it. Instead, `copyWith()` creates a NEW model with only the specified fields changed:
```dart
final updated = job.copyWith(title: 'New Title');
// original job is unchanged, updated has the new title
```

**`operator ==` and `hashCode`:**
Override equality to compare by `slug` (unique job ID) instead of memory address. This is needed so that `jobs.contains(someJob)` and `Set` operations work correctly.

---

### 4.10 `lib/data/services/api_service.dart`

The **HTTP layer** — the only place in the entire app that makes HTTP requests.

```dart
class ApiService {
  ApiService({DioClient? client}) : _client = client ?? DioClient.instance;
  // If no client passed (normal use), use the singleton.
  // This pattern allows injecting a mock client in tests.
  
  Future<Map<String, dynamic>> fetchJobs() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      AppConstants.jobsEndpoint, // '/api/job-board-api'
    );
    // Dio's generic <Map<String, dynamic>> tells it to auto-decode JSON
    return response.data!;
  }
}
```

**Why is this separate from the Repository?**
- `ApiService` only knows about HTTP. It knows URLs, headers, and raw JSON.
- `JobRepository` knows about `JobModel`. It knows how to parse raw JSON into typed objects.
- If the API changes its URL format, only `ApiService` changes.
- If the `JobModel` fields change, only the Repository parsing logic changes.

---

### 4.11 `lib/data/repositories/job_repository.dart`

The **data coordinator** between the HTTP world and the Dart/Flutter world.

```dart
Future<List<JobModel>> getJobs() async {
  final raw = await _apiService.fetchJobs(); // Get raw JSON map
  return _parseJobList(raw);                 // Convert to typed models
}

List<JobModel> _parseJobList(Map<String, dynamic> raw) {
  final dynamic data = raw['data']; // The API wraps jobs in a 'data' key
  if (data == null || data is! List) return const [];
  
  return data
    .whereType<Map<String, dynamic>>() // Only keep valid JSON objects
    .map(JobModel.fromJson)            // Convert each to a JobModel
    .toList();
}
```

**The API Response Structure:**
```json
{
  "data": [
    { "title": "Senior Dev", "company_name": "Acme", ... },
    { "title": "Flutter Dev", "company_name": "Google", ... }
  ]
}
```
`raw['data']` extracts the array. Then `.map(JobModel.fromJson)` runs `fromJson` on each element, producing a `List<JobModel>`.

**Key rule:** No UI imports, no GetX imports, no `Get.something` in this file. It's pure data logic.

---

### 4.12 `lib/modules/dashboard/bindings/dashboard_binding.dart`

**Bindings** are GetX's dependency injection mechanism. When you navigate to a route, GetX automatically calls the binding's `dependencies()` method before creating the view.

```dart
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiService>(
      () => ApiService(client: DioClient.instance),
    );
    Get.lazyPut<JobRepository>(
      () => JobRepository(apiService: Get.find<ApiService>()),
    );
    Get.lazyPut<DashboardController>(
      () => DashboardController(jobRepository: Get.find<JobRepository>()),
    );
  }
}
```

**`Get.lazyPut<T>(() => T())`:**
- `lazyPut` = Create the object only when it's first requested via `Get.find<T>()`, not immediately.
- `<ApiService>` = the type token, like a key in a HashMap.
- `() => ApiService(...)` = the factory lambda that creates the instance.

**`Get.find<ApiService>()`:**
Looks up the already-created `ApiService` from GetX's registry. Since we registered it with `lazyPut` above, it either creates it (if first call) or returns the existing instance.

**Dependency Order Matters:**
```
ApiService → JobRepository → DashboardController
```
Each one depends on the one before it, so they must be registered in this exact order.

**Why not `Get.put()` instead of `Get.lazyPut()`?**
`Get.put()` creates immediately. `Get.lazyPut()` creates only when first needed and disposes when the route is closed (memory management). For production apps, `lazyPut` is better.

---

### 4.13 `lib/modules/dashboard/controllers/dashboard_controller.dart`

The **brain** of the dashboard screen. This is the most important file in the project.

**`extends GetxController`:**
The base class for all GetX controllers. It provides lifecycle methods (`onInit`, `onReady`, `onClose`) and utilities like `debounce`, `ever`, `once`.

**Reactive Variables (`.obs`):**
In GetX, `.obs` converts any variable into a reactive "observable". When the value changes, only the widgets that are reading that variable rebuild — nothing else.

```dart
final RxBool isLoading = false.obs;
// isLoading is now an RxBool
// Read its value:  isLoading.value
// Change its value: isLoading.value = true  ← triggers UI rebuild
```

| Declaration | Type | Description |
|---|---|---|
| `false.obs` | `RxBool` | Reactive boolean |
| `''.obs` | `RxString` | Reactive string |
| `<JobModel>[].obs` | `RxList<JobModel>` | Reactive list |
| `<String>{}.obs` | `RxSet<String>` | Reactive set |

**`onInit()`:**
Called automatically when the controller is created (injected via binding). It's like `componentDidMount` in React or `onCreate` in Android. Here we:
1. Load bookmarks from storage
2. Set up the search debounce listener
3. Trigger the initial API fetch

**`debounce(searchQuery, (_) => _applyFilter(), time: Duration(milliseconds: 350))`:**
Debouncing means: "Wait until the user stops typing for 350ms before running the filter." Without debounce, `_applyFilter()` would run on every single keystroke (very wasteful if the list is large). This is a built-in GetX utility — no third-party library needed.

```
User types 'Flutter':
  F         → wait...
   l        → reset timer, wait...
    u       → reset timer, wait...
     t      → reset timer, wait...
      t     → reset timer, wait...
       e    → reset timer, wait...
        r   → reset timer... 350ms pass... THEN _applyFilter()
```

**`fetchJobs()`:**
```dart
Future<void> fetchJobs() async {
  isLoading.value = true;  // → Shimmer shows in UI
  hasError.value = false;
  try {
    final result = await _jobRepository.getJobs(); // Network call
    jobs.assignAll(result);  // Update the list reactively
    _applyFilter();          // Apply any active search
  } catch (e) {
    hasError.value = true;    // → Error view shows in UI
    errorMessage.value = e.toString(); // Human-readable from NetworkExceptions
  } finally {
    isLoading.value = false; // → Shimmer hides, list or error shows
  }
}
```

**`jobs.assignAll(result)` vs `jobs = result`:**
You can't reassign an `RxList` directly with `=`. `assignAll()` clears the existing list and adds all new items while keeping the reactive wrapper — so the UI automatically detects the change.

**`refreshJobs()`:**
Almost identical to `fetchJobs()` but doesn't set `isLoading = true`. This is intentional — during pull-to-refresh, the user can already see the list. We don't want to replace it with a shimmer, just silently update it.

**`_applyFilter()`:**
```dart
void _applyFilter() {
  final q = searchQuery.value;
  if (q.isEmpty) {
    filteredJobs.assignAll(jobs); // Show everything
    return;
  }
  filteredJobs.assignAll(
    jobs.where((job) {
      return job.title.toLowerCase().contains(q) ||
             job.companyName.toLowerCase().contains(q) ||
             job.location.toLowerCase().contains(q);
    }).toList(),
  );
}
```
The view always reads from `filteredJobs`, never from `jobs` directly. This clean separation means search filtering never touches the original data.

**`toggleBookmark(slug)`:**
`slug` is a unique identifier for each job (like a URL-friendly ID). The `bookmarks` is an `RxSet<String>` — a reactive set of bookmarked slugs.
```dart
if (bookmarks.contains(slug)) {
  bookmarks.remove(slug); // Un-bookmark
  Get.snackbar('Bookmark Removed', '...');
} else {
  bookmarks.add(slug); // Bookmark
  Get.snackbar('Bookmark Saved', '...');
}
_persistBookmarks(); // Save to storage immediately
```

**`_loadBookmarks()` / `_persistBookmarks()`:**
```dart
void _loadBookmarks() {
  // Read from storage. Returns null if key doesn't exist yet.
  final stored = _storage.read<List<dynamic>>(AppConstants.bookmarksKey);
  if (stored != null) {
    bookmarks.addAll(stored.cast<String>());
    // .cast<String>() converts List<dynamic> → List<String>
  }
}

void _persistBookmarks() {
  // Convert the Set to a List (storage can't serialize a Set directly)
  _storage.write(AppConstants.bookmarksKey, bookmarks.toList());
}
```
GetStorage stores data in a key-value store backed by a JSON file on disk. It survives app restarts.

---

### 4.14 `lib/modules/dashboard/views/dashboard_view.dart`

The **UI for the dashboard screen**. Contains zero business logic.

**`extends GetView<DashboardController>`:**
`GetView<T>` is GetX's shortcut. It automatically provides a `controller` property that resolves to the injected `DashboardController`. Equivalent to manually writing `Get.find<DashboardController>()` in every method.

**`NestedScrollView`:**
A scroll view that allows the `AppBar` to collapse/float while the list scrolls. The `headerSliverBuilder` returns the sliver app bar, and `body` contains the content.

**`SliverAppBar`:**
A special app bar that works inside a scroll view. `floating: true` + `snap: true` means it hides when scrolling down but re-appears instantly when you scroll up a tiny bit.

**`RichText` with `TextSpan`:**
Used to show "Hire" (dark) + "Hub" (primary color) in the same line with different styles. Regular `Text` widget only supports one style.

**`Obx(() { ... })`:**
This is GetX's reactive widget builder. Any `Rx` variable read inside `Obx` causes **only this specific Obx** to rebuild when that variable changes — not the entire screen. This is GetX's superpower over `setState()`.

```dart
// This Obx rebuilds ONLY when isLoading, hasError, or filteredJobs changes
Obx(() {
  if (controller.isLoading.value) return const LoadingView();
  if (controller.hasError.value) return ErrorView(...);
  if (controller.filteredJobs.isEmpty) return const EmptyView();
  return RefreshIndicator(child: ListView(...));
})
```

**`RefreshIndicator`:**
Flutter's built-in pull-to-refresh widget. Wraps a scrollable widget and shows a circular spinner when the user pulls down. `onRefresh` takes a `Future<void> Function()` — when the user pulls, it calls `controller.refreshJobs()` and waits for it to complete before hiding the spinner.

**`ListView.separated`:**
Like `ListView.builder` but automatically adds a separator widget between each item.
- `itemCount` → total number of items
- `itemBuilder` → function called for each item, returning the widget
- `separatorBuilder` → function returning the widget between items
- `physics: AlwaysScrollableScrollPhysics()` → ensures the list is always scrollable even when it has few items (needed for RefreshIndicator to work when list is short)

---

### 4.15 `lib/modules/dashboard/widgets/job_card.dart`

A **reusable card widget** for displaying a single job listing. This is intentionally a separate file — not embedded in the view — because it has its own sub-widgets and logic.

**`Hero` widget:**
```dart
return Hero(
  tag: 'job_${job.slug}',
  child: ...
);
```
`Hero` creates a **shared element transition** between two screens. When you tap a job card and navigate to detail, the card "flies" to the new screen position smoothly. The `tag` must be unique and match between the list and detail screen. Here we use `job_${job.slug}` to make each card's tag unique.

**`Material` + `InkWell`:**
```dart
Material(
  type: MaterialType.transparency,
  child: InkWell(
    borderRadius: ...,
    onTap: () => Get.toNamed(AppRoutes.jobDetail, arguments: job),
    child: Card(...)
  )
)
```
`Card` already has a Material surface, but it doesn't propagate tap ripple effects to its children properly when wrapped in `Hero`. The `Material(type: transparency)` + `InkWell` trick gives us the ink ripple (tap effect) on the card. The `borderRadius` on `InkWell` ensures the ripple effect also has rounded corners.

**`Obx()` inside the card:**
```dart
Obx(() {
  final isBookmarked = controller.isBookmarked(job.slug);
  return AnimatedSwitcher(
    child: IconButton(
      key: ValueKey(isBookmarked), // ← Key tells AnimatedSwitcher the child changed
      icon: Icon(isBookmarked ? Icons.favorite_rounded : Icons.favorite_border_rounded),
    ),
  );
})
```
Only the bookmark icon rebuilds when bookmark state changes. The rest of the card stays unchanged.

**`AnimatedSwitcher`:**
Animates between two widgets. When `isBookmarked` changes, `AnimatedSwitcher` smoothly transitions from the unfilled heart to the filled heart using `ScaleTransition` (pop effect). The `ValueKey(isBookmarked)` tells Flutter that the two states are different widgets (needed for the animation to trigger).

**`_CompanyAvatar`:**
A private sub-widget (prefixed `_` = private to this file) that shows the first 2 letters of the company name in a colored box. Used when no company logo is available.

**`_MetaChip`, `_RemoteBadge`, `_JobTypeBadge`:**
Small private widgets for the info chips at the bottom of the card. Breaking them into separate classes keeps `build()` readable and clean.

---

### 4.16 `lib/modules/job_detail/bindings/job_detail_binding.dart`

```dart
class JobDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobDetailController>(() => JobDetailController());
  }
}
```

Minimal — the job detail controller has no dependencies because it receives the `JobModel` via navigation arguments (not from a new API call).

---

### 4.17 `lib/modules/job_detail/controllers/job_detail_controller.dart`

```dart
class JobDetailController extends GetxController {
  final Rx<JobModel?> job = Rx<JobModel?>(null);

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments; // Read navigation arguments
    if (args is JobModel) {
      job.value = args;
    }
  }
}
```

**`Get.arguments`:**
When `DashboardView` navigates with `Get.toNamed(AppRoutes.jobDetail, arguments: job)`, the `job` object is passed along. The detail controller picks it up from `Get.arguments`. No second API call is needed — the data is already in memory.

**`Rx<JobModel?>`:**
A reactive wrapper around a nullable `JobModel`. The `?` means it starts as `null` and becomes populated in `onInit`. The view checks for null before rendering.

---

### 4.18 `lib/modules/job_detail/views/job_detail_view.dart`

**`CustomScrollView` with Slivers:**
Regular `ListView` and `Column` don't support collapsing app bars. `CustomScrollView` uses "slivers" — scrollable pieces that the scroll view manages together.
- `SliverAppBar` → The collapsing header
- `SliverToBoxAdapter` → Wraps a regular widget (the detail content) so it can live inside a `CustomScrollView`

**`SliverAppBar` with `FlexibleSpaceBar`:**
```dart
SliverAppBar(
  expandedHeight: 200,  // Height when fully expanded
  pinned: true,         // AppBar stays visible even when collapsed
  stretch: true,        // Expand beyond 200 when over-scrolled
  flexibleSpace: FlexibleSpaceBar(
    title: Text(job.title),   // Shows in the bar when collapsed
    background: _AppBarGradient(...), // The big background when expanded
    stretchModes: [StretchMode.zoomBackground, StretchMode.fadeTitle],
  )
)
```
When the user scrolls down, the 200px gradient header collapses into a standard 56px app bar with just the title. `pinned: true` keeps the app bar always visible. `stretchModes` adds a zoom effect when over-scrolling upward.

**`flutter_html` — `Html` widget:**
```dart
Html(
  data: job.description, // Raw HTML string from the API
  style: {
    'body': Style(fontSize: FontSize(15), color: colorScheme.onSurface),
    'a': Style(color: colorScheme.primary),
  },
)
```
The Arbeitnow API returns job descriptions as HTML (`<p>`, `<ul>`, `<strong>`, etc.). `flutter_html`'s `Html` widget parses this HTML and renders it as proper Flutter widgets. The `style` map lets you override CSS-like styles for any HTML tag.

**Fixed `bottomNavigationBar`:**
The `Scaffold`'s `bottomNavigationBar` property is always rendered above the keyboard and above the content scroll area. This is where we put the "Apply Now" button so it's always visible regardless of scroll position.

---

### 4.19 `lib/modules/job_detail/widgets/apply_button.dart`

```dart
Future<void> _handleApply(BuildContext context) async {
  if (jobUrl.trim().isEmpty) { _showError('No URL provided.'); return; }
  
  final uri = Uri.tryParse(jobUrl); // Returns null if URL is malformed
  if (uri == null || !uri.hasScheme) { _showError('Invalid URL.'); return; }
  
  final canOpen = await canLaunchUrl(uri); // Check if device can handle URL
  if (!canOpen) { _showError('Cannot open URL.'); return; }
  
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
```

**URL Validation Chain:**
1. Empty check → common if API sends empty string
2. `Uri.tryParse()` → checks basic URL structure (returns null for completely invalid strings)
3. `!uri.hasScheme` → checks for `https://` prefix (without it, the OS doesn't know what app to open it with)
4. `canLaunchUrl()` → checks if any installed app can handle this URL
5. `launchUrl(mode: externalApplication)` → opens in the device's default browser (not in a WebView inside the app)

**`Get.snackbar()` for errors:**
Instead of showing a dialog (which blocks the UI and requires a dismiss tap), a snackbar slides up from the bottom, shows the message, and auto-dismisses. Less intrusive for non-critical errors.

---

### 4.20 `lib/shared/widgets/error_view.dart`

A **stateless, reusable** error display widget. Accepts `message` and `onRetry` as parameters — it doesn't know anything about the controller. This makes it usable on ANY screen that can have errors, not just the dashboard.

**`FilledButton`:**
Material 3's solid-filled button variant. More prominent than `TextButton` but different from `ElevatedButton` (which has a drop shadow). In Material 3, `FilledButton` is the primary action button.

**`FilledButton.styleFrom(...)`:**
Overrides the default filled button shape to use our rounded corners. The theme provides the color.

---

### 4.21 `lib/shared/widgets/loading_view.dart`

**Shimmer effect:**
The shimmer package provides `Shimmer.fromColors(baseColor, highlightColor, child)`. The child widget (our fake skeleton cards) is rendered with an animated gradient that sweeps across — creating the "shimmer" effect seen in Facebook, LinkedIn, etc. during loading.

**Why Shimmer > CircularProgressIndicator:**
A spinner says "something is loading". A shimmer says "content is loading and here's roughly what shape it will be". This dramatically reduces perceived loading time because users are cognitively prepared for the content layout.

**Dark-mode aware colors:**
```dart
final baseColor = isDark ? Color(0xFF2A2A2A) : Color(0xFFE0E0E0);
final highlightColor = isDark ? Color(0xFF3A3A3A) : Color(0xFFF5F5F5);
```
The shimmer colors are different in dark vs light mode to ensure the effect is visible against the background.

**`_ShimmerJobCard`:**
A private widget that mirrors the exact layout of `JobCard` — same height, same row structure, same position for avatar/title/location — but with gray boxes instead of content. When real data loads and replaces this, the transition feels seamless because the shape was already there.

---

### 4.22 `lib/shared/widgets/empty_view.dart`

Shown when the search filter returns zero results. Key design decision: use an emoji instead of an image (no asset needed, renders consistently across platforms).

**`const Text('🔍', style: TextStyle(fontSize: 64))`:**
The `const` keyword here means this widget is created at compile time and reused — Flutter doesn't reconstruct it every time this widget builds. A small but good performance habit.

---

### 4.23 `lib/shared/widgets/search_bar_widget.dart`

```dart
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    required this.controller,    // TextEditingController
    required this.onChanged,     // Called on every keystroke
    this.onClear,               // Optional: called when X is tapped
    this.hint = 'Search...',
  });
```

**Why pass `TextEditingController` from outside?**
The dashboard view creates the `TextEditingController` and passes it in. This means:
1. The view owns the controller's lifecycle (dispose when widget is removed).
2. The `SearchBarWidget` itself has zero state — it's purely visual.
3. The controller can be used elsewhere (e.g., to programmatically clear the field).

**`ValueListenableBuilder<TextEditingValue>`:**
This rebuilds only the suffix (clear button) whenever the text field's content changes. It listens to the `TextEditingController` which implements `ValueListenable`. The clear button is shown/hidden using `AnimatedOpacity`:
```dart
AnimatedOpacity(
  opacity: value.text.isEmpty ? 0 : 1, // Fade in/out
  child: IconButton(icon: Icon(Icons.close_rounded), ...),
)
```
When text is empty, opacity is 0 (invisible but still takes space, preventing layout shift).

---

## 5. How Data Flows Through the App

### Initial Load
```
App starts
  → main() initializes GetStorage
  → GetMaterialApp navigates to '/'
  → DashboardBinding.dependencies() runs
      → Creates DioClient.instance (singleton)
      → Creates ApiService with DioClient
      → Creates JobRepository with ApiService
      → Creates DashboardController with JobRepository
  → DashboardController.onInit() runs
      → _loadBookmarks() reads from GetStorage
      → debounce() sets up search listener
      → fetchJobs() is called
          → isLoading.value = true  (UI shows shimmer)
          → JobRepository.getJobs()
              → ApiService.fetchJobs()
                  → Dio.get('/api/job-board-api')
                  → HTTP response received
                  → LoggingInterceptor logs it
                  → Response.data returned
              → _parseJobList() converts JSON → List<JobModel>
          → jobs.assignAll(result)  (UI updates)
          → _applyFilter()  (filteredJobs matches jobs)
          → isLoading.value = false  (shimmer hides, list shows)
```

### Search Flow
```
User types 'Flutter'
  → TextField.onChanged fires
  → SearchBarWidget calls onChanged('Flutter')
  → DashboardView calls controller.onSearchChanged('Flutter')
  → searchQuery.value = 'flutter' (lowercased)
  → debounce waits 350ms
  → _applyFilter() runs
      → filteredJobs.assignAll(jobs.where(title contains 'flutter'))
  → Only the Obx() wrapping the ListView rebuilds
  → ListView now shows filtered results
```

### Navigation Flow
```
User taps a JobCard
  → InkWell.onTap fires
  → Get.toNamed('/job-detail', arguments: job)
  → GetX looks up AppPages.routes for '/job-detail'
  → JobDetailBinding.dependencies() runs
      → Creates JobDetailController
  → JobDetailView is built
  → JobDetailController.onInit() runs
      → Get.arguments returns the JobModel
      → job.value = the JobModel
  → Obx() in JobDetailView reads job.value and renders
```

### Bookmark Flow
```
User taps heart icon on JobCard
  → IconButton.onPressed fires
  → controller.toggleBookmark(job.slug)
      → slug added to bookmarks RxSet
      → Get.snackbar shows 'Bookmark Saved'
      → _persistBookmarks() writes to GetStorage
  → Obx() watching bookmarks.contains(slug) rebuilds
  → AnimatedSwitcher transitions from outline to filled heart
  → Badge counter on AppBar rebuilds (different Obx)
```

---

## 6. GetX Concepts Explained

### Reactive Variables vs Regular Variables

```dart
// Regular variable — changing this does NOTHING to the UI
String name = 'Alice';
name = 'Bob'; // UI doesn't know this changed

// Reactive variable — changing this automatically updates the UI
RxString name = 'Alice'.obs;
name.value = 'Bob'; // Any Obx() reading name.value rebuilds
```

### Obx vs GetBuilder

| `Obx` | `GetBuilder` |
|---|---|
| Reads `.value` from Rx variables | Uses `update()` to trigger rebuild |
| Fine-grained — rebuilds only what changed | Rebuilds the whole GetBuilder block |
| Automatic dependency tracking | Must specify controller type |
| **Used in this project** | Not used — more verbose |

### GetX Lifecycle Methods

| Method | When called | Purpose |
|---|---|---|
| `onInit()` | Right after controller is created | Initial setup, API calls |
| `onReady()` | After first `build()` completes | Post-render work |
| `onClose()` | When controller is disposed | Cleanup, cancel subscriptions |

### Get.find vs Get.put vs Get.lazyPut

| Method | Creates when | Disposes when |
|---|---|---|
| `Get.put()` | Immediately when called | `Get.delete()` or never |
| `Get.lazyPut()` | First `Get.find()` call | Route is closed |
| `Get.find()` | Never (only retrieves) | N/A |

---

## 7. Widgets Reference

Every Flutter widget used in this project:

| Widget | Purpose | File |
|---|---|---|
| `GetMaterialApp` | Root app widget with GetX features | main.dart |
| `StatelessWidget` | Base for all UI components | all widgets |
| `GetView<T>` | Stateless widget with auto controller access | views |
| `Scaffold` | Screen with app bar, body, bottom bar | views |
| `NestedScrollView` | Scrolling with collapsing header | dashboard_view |
| `SliverAppBar` | Collapsible app bar in scroll view | both views |
| `FlexibleSpaceBar` | Expanding/collapsing content in SliverAppBar | job_detail_view |
| `CustomScrollView` | Manual sliver-based scroll view | job_detail_view |
| `SliverToBoxAdapter` | Wraps normal widget for CustomScrollView | job_detail_view |
| `Obx` | GetX reactive rebuild wrapper | views + widgets |
| `Hero` | Shared element navigation animation | job_card |
| `Material` | Material surface (needed for ink effects) | job_card |
| `InkWell` | Tappable with ink ripple animation | job_card |
| `Card` | Elevated surface with shadow | job_card (via theme) |
| `Padding` | Adds space around a widget | everywhere |
| `EdgeInsets` | Defines padding values | everywhere |
| `Column` | Vertical layout of children | everywhere |
| `Row` | Horizontal layout of children | everywhere |
| `Expanded` | Takes remaining space in Row/Column | everywhere |
| `Flexible` | Like Expanded but optional | job_card |
| `SizedBox` | Fixed-size space / gap | everywhere |
| `ListView.separated` | Scrollable list with separators | dashboard_view |
| `RefreshIndicator` | Pull-to-refresh functionality | dashboard_view |
| `AnimatedSwitcher` | Animates between two widgets | job_card |
| `AnimatedOpacity` | Fades a widget in/out | search_bar_widget |
| `AnimatedContainer` | Animates container property changes | search_bar_widget |
| `Icon` | Material icon | everywhere |
| `IconButton` | Tappable icon | dashboard_view, job_card |
| `Text` | Renders a string | everywhere |
| `RichText` | Text with multiple styles | dashboard_view |
| `TextSpan` | Styled text segment for RichText | dashboard_view |
| `TextField` | Text input field | search_bar_widget |
| `ValueListenableBuilder` | Rebuilds when a ValueListenable changes | search_bar_widget |
| `ElevatedButton` | Filled button with elevation | error_view |
| `FilledButton` | Material 3 filled button | error_view |
| `ElevatedButton.icon` | Button with icon + label | apply_button |
| `Container` | Box with decoration, padding, constraints | everywhere |
| `BoxDecoration` | Visual decoration for Container | everywhere |
| `BorderRadius.circular` | Rounded corners | everywhere |
| `LinearGradient` | Color gradient | job_detail_view |
| `Stack` | Layered widget positioning | dashboard_view (badge) |
| `Positioned` | Absolute position inside Stack | dashboard_view (badge) |
| `Wrap` | Flowing layout (wraps to next line) | job_detail_view |
| `Chip` | Material chip / tag widget | job_detail_view |
| `Divider` | Horizontal rule | job_card |
| `Center` | Centers its child | error_view, empty_view |
| `Align` | Aligns child within bounds | job_detail_view |
| `SafeArea` | Avoids OS notch/navigation bar | apply_button |
| `CircularProgressIndicator` | Loading spinner | job_detail_view |
| `Shimmer.fromColors` | Animated shimmer effect | loading_view |
| `Html` (flutter_html) | Renders HTML as Flutter widgets | job_detail_view |

---

## 8. Common Patterns & Why We Use Them

### Pattern: Private Constructor for Utility Classes
```dart
abstract class AppConstants {
  AppConstants._(); // Can't be instantiated
}
```
Prevents `final c = AppConstants()` which would be meaningless. The `._()` is a named private constructor that makes instantiation impossible from outside the file.

### Pattern: Named Parameters with `required`
```dart
const JobCard({
  super.key,           // passes key to parent StatelessWidget
  required this.job,   // must be provided
  required this.controller, // must be provided
});
```
Named parameters prevent ordering mistakes. `required` forces callers to provide the value — you can't accidentally forget it (compile error, not runtime crash).

### Pattern: `super.key` in Widget Constructors
Every custom widget should accept a `Key` so Flutter can uniquely identify it in the widget tree. `super.key` passes it to the parent `StatelessWidget`. This is needed for `AnimatedSwitcher` and performance optimization.

### Pattern: `const` Constructors
```dart
const ErrorView({super.key, required this.message, required this.onRetry});
```
Widgets marked `const` are cached by Flutter. If you call `const ErrorView(message: 'X', onRetry: fn)` twice with the same arguments, Flutter reuses the same instance — zero rebuild cost.

### Pattern: Private Widget Classes (`_ClassName`)
Files like `job_card.dart` define `_CompanyAvatar`, `_MetaChip`, etc. with an underscore prefix — Dart's convention for "private to this file". This keeps the public API of the file clean (only `JobCard` is exported) while organizing the internal structure.

### Pattern: `late final`
```dart
late final Dio _dio;
```
`late` = "I promise this will be initialized before it's used, just not right now." `final` = "Once set, it can never change." Together: initialize once in the constructor body, never change again.

### Pattern: Method Chaining (Cascade)
Not used heavily here, but `_dio.interceptors.addAll([...])` shows the Dart style of chaining on the same object.

### Pattern: `whereType<T>()`
```dart
data.whereType<Map<String, dynamic>>()
```
Filters a list to only elements of type `T`, automatically casting them. Safer than `cast<T>()` which throws if any element is the wrong type.

---

## How to Run This Project

```bash
# 1. Make sure Flutter is installed
flutter --version

# 2. Get all dependencies from pubspec.yaml
flutter pub get

# 3. Run on connected device or emulator
flutter run

# 4. Check code quality (should return "No issues found!")
flutter analyze
```

---

*This project was built as a placement evaluation showcasing Clean Architecture,*
*GetX reactive state management, and production Flutter best practices.*
