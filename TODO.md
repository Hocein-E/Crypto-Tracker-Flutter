# TODO

- [ ] Fix Flutter web compile errors by aligning SDK + dependency versions.
  - [ ] Update `pubspec.yaml`:
    - [ ] Set Dart SDK constraint to allow current Flutter/Dart (>=3.0.0 <4.0.0).
    - [ ] Upgrade Firebase packages (`firebase_core`, `firebase_auth`, `cloud_firestore`).
    - [ ] Upgrade `syncfusion_flutter_charts` to a compatible version.
  - [ ] Run `flutter clean` and `flutter pub get`.
  - [ ] Run `flutter run -d edge` and confirm it compiles.

