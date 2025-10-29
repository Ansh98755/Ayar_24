# AI Agent Instructions for Ayar App

## Project Overview
This is a Flutter mobile application built using Flutter SDK ^3.7.2. The project follows Clean Architecture principles with a feature-first organization approach.

## Project Structure
```
lib/
├── main.dart                    # Application entry point
├── app.dart                     # App widget + routing
├── injection.dart               # Dependency injection setup
│
├── core/                        # App-wide reusable code
│   ├── constants/              # App constants
│   ├── theme/                  # App theming
│   ├── utils/                  # Common utilities
│   ├── localization/          # i18n support
│   └── network/               # Network layer setup
│
├── domain/                      # Business logic layer
│   ├── entities/              # Business objects
│   ├── repositories/          # Repository contracts
│   └── usecases/             # Business use cases
│
├── data/                        # Data layer
│   ├── models/                # Data transfer objects
│   ├── datasources/          # Remote/local data sources
│   └── repositories/         # Repository implementations
│
├── presentation/               # UI layer
│   ├── features/             # Feature modules
│   │   └── feature_name/     # Feature components
│   │       ├── bloc/         # State management
│   │       ├── view/         # Screens
│   │       └── widgets/      # Feature-specific widgets
│   └── widgets/              # Shared widgets
│
├── shared/                     # Shared components
│   ├── widgets/              # Common widgets
│   └── utils/                # Shared utilities
│
└── assets/                     # Static resources
    ├── images/
    ├── icons/
    └── fonts/
```

## Development Workflows

### Environment Setup
1. Ensure Flutter SDK ^3.7.2 is installed
2. Run `flutter pub get` to install dependencies
3. Use VS Code with Flutter extension or Android Studio with Flutter plugin for development

### Common Commands
```bash
# Install dependencies
flutter pub get

# Run the app in debug mode
flutter run

# Run tests
flutter test

# Build release version
flutter build <platform>  # ios | android | web
```

### Hot Reload
- Use `r` in terminal or the Hot Reload button in IDE while app is running to apply code changes
- Use `R` for Hot Restart when state needs to be reset

## Code Conventions

### Widget Structure
- Stateless widgets for pure UI components
- Stateful widgets when managing local state
- Follow Material Design patterns using `MaterialApp` and related widgets
- Example from `main.dart`:
```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ... configuration
    );
  }
}
```

### State Management
- Feature-level state: Use BLoC pattern with `flutter_bloc`
- Local widget state: Use `StatefulWidget` with `setState()`
- Global state: Managed through dependency injection with `get_it`

Example of a feature BLoC:
```dart
// presentation/features/feature_name/bloc/feature_bloc.dart
class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final FeatureUseCase useCase;
  
  FeatureBloc(this.useCase) : super(FeatureInitial()) {
    on<FeatureRequested>(_onFeatureRequested);
  }
}
```

### Style Guide
- Follow official [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter_lints` rules defined in `analysis_options.yaml`

## Testing
- Widget tests go in `/test` directory
- Follow naming convention: `*_test.dart`
- Use `flutter_test` package for testing widgets

## Common Issues & Solutions
- For platform-specific issues, check respective platform folders (`/ios`, `/android`)
- Use Hot Restart (Shift + R) if Hot Reload doesn't reflect changes
- Check `pubspec.yaml` for dependency version conflicts

## Architecture Guidelines

### Clean Architecture Flow
1. UI triggers events in BLoC/Cubit
2. BLoC/Cubit calls use cases
3. Use cases orchestrate repository calls
4. Repositories abstract data sources
5. Data flows from data sources up through the layers

### Adding New Features
1. Create feature directory under `presentation/features/`
2. Define domain entities and repository interfaces
3. Implement data models and repositories
4. Create BLoC/Cubit for state management
5. Build UI components

### Examples
- Entity: `domain/entities/user.dart`
- Repository: `domain/repositories/user_repository.dart`
- Use Case: `domain/usecases/get_user.dart`
- Data Model: `data/models/user_model.dart`
- BLoC: `presentation/features/user/bloc/user_bloc.dart`