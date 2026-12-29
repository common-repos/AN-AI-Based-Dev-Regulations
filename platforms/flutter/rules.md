# Flutter rules

These hold in every Flutter project.

## F1. Architecture

- **Three-layer Clean Architecture:** Presentation, Domain and Data, each with one
  responsibility. Dependencies point inward: `Presentation → Domain ← Data`.
  - Presentation may use Domain. It never imports Data.
  - Domain is pure Dart: no Flutter, no `dart:ui`, no `dio` or `drift`, no Data, no
    Presentation.
  - Data implements the repository interfaces that Domain declares.
  - No circular dependencies.
- **A package is layer-first** (`lib/src/{core,domain,data,presentation,di}`). **An app is
  feature-first** (`lib/features/<name>/{data,domain,presentation}`), and the dependency
  rule holds inside each feature.
- **Features do not import each other.** They meet through the router or app-level code
  outside `lib/features/`. Any exception is written down in the project's own rules.
- Tests in `test/architecture/` enforce these boundaries. A violation fails the build.
- **Few abstractions.** A base class must earn its keep, and carries one line of dartdoc
  that says why it exists.
- **No business logic in Presentation.** BLoC states cover every case, errors included.

## F2. Decided technology

Replacing one of these needs an approved ADR.

| Area | Decision |
| --- | --- |
| Errors | Dart 3 sealed `Result<S, F extends Failure>` |
| State | `flutter_bloc` |
| Routing | `go_router` with typed routes |
| Network | `dio`, with `retrofit` and an interceptor pipeline |
| Models | `freezed` and `json_serializable` |
| Dependency injection | `get_it`, registered by hand in one place; no generated config |
| Local data | Drift (SQLite) |
| Secure and key-value storage | `flutter_secure_storage`, `shared_preferences` |
| Theme | `flex_color_scheme` and Material 3; tokens as `ThemeExtension`s |
| Tests | `mocktail`, `bloc_test`, `alchemist` for goldens |
| Flutter | Stable, pinned with FVM; Java 17 for Android |

**Never add:** `dartz`, `fpdart`, `hive`, `hive_flutter`, `mockito`,
`flutter_form_builder`, `firebase_crashlytics`, `custom_lint`.

## F3. Code

- Look for an existing base class, widget or interface before writing your own, first in the
  project and then in the packages it uses.
- A function body has at most 50 lines, braces included. `function_length_test.dart`
  enforces it, with no exceptions: split the function.
- No repeated code; descriptive names; `const` constructors where possible.
- No hardcoded values: use constants, split by concern (`app`, `api`, `storage_keys`,
  `route_paths`, `regex_patterns`).
- `Equatable` or `freezed` for value equality.
- Package imports only, never relative ones across folders.
- Handle errors everywhere, and validate all external input.
- Strict analysis: `flutter_lints` plus `always_use_package_imports`, `avoid_print`,
  `prefer_final_locals`, `require_trailing_commas` and `avoid_dynamic_calls`.

**Names.** `<name>_model.dart`, `<name>_remote_datasource.dart`,
`<name>_local_datasource.dart`, `<name>_repository_impl.dart`, `<name>_bloc.dart`,
`<name>_event.dart`, `<name>_state.dart`, `<name>_usecase.dart`. Generated files end in
`.g.dart`, `.freezed.dart` or `.config.dart`; never edit them by hand.

## F4. Tests and checks

- Test coverage is at least 70%, generated files excluded.
- Aim for 40% unit, 30% widget, 20% integration and 10% end-to-end tests.
- Golden tests cover the shared widgets and the theme.
- Before a pull request: `dart format` and `flutter analyze` are clean, the tests pass
  (`test/architecture/` included), and coverage holds.

## F5. Updating packages

S7 applies, with `flutter pub outdated`. A package is also blocked when
it needs a newer Flutter, Android or iOS version, a `dependency_overrides` entry, or a
change to a Drift schema.

## F6. Structure

- Every app and package has `pubspec.yaml`, `analysis_options.yaml`, `lib/`,
  `test/architecture/` and `.fvmrc`, here or at the repository root.
- An app, a folder with `lib/main.dart`, also has `lib/features/` and its
  `pubspec.lock` in git. A package has `lib/src/` (F1).
- **Several apps in one repository** live in `apps/<app>/`, and code they share in
  `packages/<package>/`. The rules are installed once, in the folder that holds `apps/`.
- `regulations.sh check` reads the list in `.ai/regulations/structure/flutter.txt` (S9).
