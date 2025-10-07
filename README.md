# Aspire1

Aspire1 is a small Flutter demo app that demonstrates a Dashboard, Calendar/Tasks screen, and a Create Task UI. It is intended as a starting point for a task management-style mobile/desktop Flutter application.

This README documents how to run the project, explains the architecture and important files, describes the data model, lists known gaps, and suggests next steps to get a working persistence and task lifecycle.

## Table of contents
- Project summary
- Quick start (Windows / PowerShell)
- Dependencies
- Project structure (key files)
- Data model
- How navigation and user flows work
- Known gaps and limitations
- Recommended next steps (priority)
- Development & testing
- Contributing
- License

## Project summary

- Purpose: UI demo for a task/dashboard app with screens for overview, calendar/tasks, and task creation.
- Platforms: Cross-platform Flutter (Android, iOS, web, Windows, macOS, Linux) — the project contains platform folders for all major targets.
- Current state: Static UI components and navigation are implemented. The app ships a Hive-annotated `Task` model but persistence and state management are not yet wired to the UI.

## Quick start (Windows / PowerShell)

Prerequisites:
- Flutter SDK installed and available in your PATH.
- A target device or emulator available (see `flutter devices`).

From the project root run:

```powershell
flutter pub get
flutter run
```

To run on a specific device:

```powershell
flutter devices
flutter run -d <deviceId>
```

To run tests:

```powershell
flutter test
```

## Dependencies (from pubspec.yaml)

- flutter (SDK)
- cupertino_icons
- provider (declared but not wired)
- hive, hive_flutter (model annotated for Hive but not initialized)
- flutter_local_notifications (declared for notifications)
- intl
- uuid
- timezone

Note: Several packages are declared but currently unused in the app code. See "Known gaps" below.

## Project structure (key files)

Only important files are listed here; platform folders (android/, ios/, web/, etc.) are standard Flutter scaffolding.

- `lib/main.dart` — app entry point. Instantiates `MaterialApp` and routes to `DashboardPage`.
- `lib/dashboard.dart` — Main dashboard UI. Contains `DashboardPage` (stateful) and a number of UI components. The page navigates to the tasks (`TaskPage`) and provides a bottom navigation bar.
- `lib/task.dart` — `TaskPage` (calendar + list of tasks). Contains UI for calendar row, an "Add Task" button, and repeated static `_TaskCard` widgets.
- `lib/add_task_page.dart` — `AddTaskPage` presenting a form-like UI for creating a task. Fields are currently static (hard-coded content) and the "Create Task" button has no implementation.
- `lib/models/task_model.dart` — `Task` data class annotated with Hive annotations (`@HiveType`, `@HiveField`). The class extends `HiveObject`.
- `pubspec.yaml` — dependency manifest and SDK constraints.
- `test/widget_test.dart` — default Flutter widget test scaffold.

## Data model

Task model (from `lib/models/task_model.dart`):

- id: String
- title: String
- description: String? (nullable)
- category: String
- dueDate: DateTime
- completed: bool (default: false)

The model uses Hive annotations but the repository does not include a generated TypeAdapter or initialization code. That means the model is not yet usable with Hive until an adapter is created and Hive is initialized.

## How navigation & user flows work

- App starts at `DashboardPage`.
- The bottom navigation bar: tapping the calendar tab pushes `TaskPage`. Other tabs update local index or are no-ops.
- `TaskPage` has an "Add Task" button that pushes `AddTaskPage`.
- `AddTaskPage` UI allows selecting category, shows start/end times and description, and contains a "Create Task" button (currently does nothing).

Typical intended flow: Dashboard -> Calendar/Tasks -> Add Task -> (create task) -> Back to Tasks

## Known gaps and limitations

1. Persistence not implemented
	- There is no Hive initialization (no `Hive.initFlutter()`), no `registerAdapter(...)`, and no open box. The `Task` model is annotated but its TypeAdapter is not present.
2. State management not wired
	- `provider` is declared but not used. UI components use hard-coded static content instead of a live, reactive task list.
3. Buttons and callbacks
	- Several `onPressed` handlers are empty (for example in `AddTaskPage` the create button is a no-op; some back buttons are not popping the navigator). This prevents tasks from being created or navigated back in some places.
4. Tests
	- No unit tests cover model serialization, provider behavior, or Add Task form validation.
5. Notifications not set up
	- `flutter_local_notifications` and `timezone` packages are declared but not configured or used.

## Recommended next steps (priority)

1. Implement Hive persistence
	- Add a `TaskAdapter` (either hand-written or with `hive_generator` + `build_runner`).
	- Initialize Hive in an async `main()` (use `hive_flutter`'s `Hive.initFlutter()`), register the adapter, and open a box (for example `tasksBox`).

2. Add a `TaskProvider` using `ChangeNotifier` and wire it with `provider`
	- The provider should load tasks from Hive, expose methods to add/update/delete tasks, and notify listeners.
	- Wrap `MaterialApp` with `ChangeNotifierProvider` so `TaskPage`, `DashboardPage`, and `AddTaskPage` can consume the provider.

3. Implement Add Task form functionality
	- Replace static fields with `TextFormField` widgets and real inputs for title, description, date/time/category.
	- On submit, create a `Task` (use `uuid` for `id`), persist to Hive, update provider, and navigate back.

4. Replace static `_TaskCard` widgets with a `ListView.builder` driven by the provider's task list.

5. Optionally: implement notifications for due tasks
	- Configure `flutter_local_notifications` and `timezone` to schedule local notifications when tasks are due.

6. Add tests
	- Unit tests for Task adapter (serialization), provider behavior, and widget tests for the Add Task flow.

## Development & testing

- Static analysis:

```powershell
flutter analyze
```

- Run unit & widget tests:

```powershell
flutter test
```

- To generate Hive adapters using code generation (if using `hive_generator`):

1. Add dev dependencies in `pubspec.yaml`:

```yaml
dev_dependencies:
  build_runner: any
  hive_generator: any
```

2. Create `part` directives and annotations in `models/task_model.dart`, then run:

```powershell
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

Or write a manual `TypeAdapter<Task>` and register it in `main.dart`.

## Contributing

You're welcome to contribute. Recommended small tasks for contributors:
- Wire Hive and add a `TaskAdapter`.
- Implement `TaskProvider` and update UI to use provider's data.
- Implement Add Task form validation and create/save behavior.
- Add unit and widget tests for the above flows.

Please open PRs against the `main` branch and include a short description of the changes and any manual steps to run.

## License

This repository currently does not include a LICENSE file. Add one if you intend to share or publish the project (for example, `MIT` or `Apache-2.0`).

---

If you want, I can implement the persistence and provider integration now: I would add a `TaskProvider`, initialize Hive in `main.dart`, create/register a `TaskAdapter`, and wire `AddTaskPage` to create and save tasks. Tell me to "implement persistence" and I'll make the necessary code changes and run tests/build checks.
