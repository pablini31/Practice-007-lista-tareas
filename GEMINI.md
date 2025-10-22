# Project Overview

This is a Flutter project called "Javerage Todos". It's an example todos app that showcases bloc state management patterns.

**Key Technologies:**

*   Flutter
*   Dart
*   Bloc (for state management)

**Architecture:**

The project now follows a feature-driven architecture, with a `core` directory for shared code and a `features` directory for individual features. The `core` directory contains common utilities, theme definitions, and the main application entry point (`app.dart`, `bootstrap.dart`). Individual features like `counter` are now expected to reside within the `features` directory. It also includes a `packages` directory, which contains local packages for `local_storage_todos_api` and `todos_api`.

# Building and Running

This project contains 3 flavors:

*   development
*   staging
*   production

To run the desired flavor either use the launch configuration in VSCode/Android Studio or use the following commands:

```sh
# Development
$ flutter run --flavor development --target lib/main_development.dart

# Staging
$ flutter run --flavor staging --target lib/main_staging.dart

# Production
$ flutter run --flavor production --target lib/main_production.dart
```

# Running Tests

To run all unit and widget tests use the following command:

```sh
$ very_good test --coverage --test-randomize-ordering-seed random
```

# Development Conventions

*   **State Management:** The project uses the Bloc library for state management.
*   **Testing:** The project uses `flutter_test`, `bloc_test`, and `mocktail` for testing.
*   **Internationalization:** The project uses `flutter_localizations` for internationalization.
*   **Code Style:** The project uses `very_good_analysis` for code style analysis.
