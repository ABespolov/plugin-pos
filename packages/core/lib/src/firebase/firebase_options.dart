import 'package:firebase_core/firebase_core.dart';

/// Hand-written: a `demo-` project is served by the emulator without credentials
/// and cannot reach production. `flutterfire configure` replaces this file.
abstract final class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-plugin-pos',
  );
}
