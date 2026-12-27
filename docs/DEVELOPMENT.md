# DEVELOPMENT

Use Flutter stable (tested SDK: 3.50.4, Dart 3.14.4). The repository root is
the mobile app. There is no server, container, database setup or legacy import.

```sh
flutter pub get
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter run
```

Regenerate `lib/database.g.dart` after schema edits. Keep the generated file and
`pubspec.lock` in version control. Check `flutter pub outdated --no-transitive`
before upgrading packages.

## DEVICES

- Android: install the SDK and JDK, review SDK licences and verify `flutter doctor`.
  Register the signing certificate used by the build with Google. Release signing
  must be configured privately; the app does not use debug keys for release.
- iOS: use macOS, Xcode and an appropriate signing team. Configure Google URL
  handling as described in [Integrations](INTEGRATIONS.md).

## RELEASE CHECKS

Work locally on `dev`. Review the release through a single PR to `main`.
Before shipping, run a signed device build, cold-start in airplane mode, import
representative files and restore an encrypted backup on a clean install.
Exercise both provider accounts, denied scopes, quota exhaustion, cancelled
sign-in, interrupted writes and reconnect. Inspect private playlist order and
links in each destination. Validate large text, screen reader navigation and
dark mode on small screens.
