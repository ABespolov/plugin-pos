import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/src/firebase/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

/// `--dart-define=USE_FIREBASE_EMULATOR=false` the day there is a project.
const bool useFirebaseEmulator = bool.fromEnvironment(
  'USE_FIREBASE_EMULATOR',
  defaultValue: true,
);

const String _emulatorHost = 'localhost';
const int _firestoreEmulatorPort = 8080;
const int _authEmulatorPort = 9099;

/// `useFirestoreEmulator` throws once Firestore has been used, and hot restart
/// re-runs `main`.
bool _emulatorWired = false;

/// Reports rather than throws, and is safe to call again: the caller runs the
/// app either way, and [uidProvider] is what the failure reaches the screen
/// through — see docs/FIRESTORE.md on a listener opened before there is a uid.
Future<void> initialiseFirebase() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    if (useFirebaseEmulator && !_emulatorWired) {
      _emulatorWired = true;
      FirebaseFirestore.instance.useFirestoreEmulator(
        _emulatorHost,
        _firestoreEmulatorPort,
      );
      await FirebaseAuth.instance.useAuthEmulator(
        _emulatorHost,
        _authEmulatorPort,
      );
    }

    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'core',
        context: ErrorDescription('starting Firebase'),
      ),
    );
  }
}

/// Starts the SDK before it listens, so invalidating this provider retries the
/// whole start-up and not just the listener over a session that never arrived.
final uidProvider = StreamProvider<String?>((ref) async* {
  await initialiseFirebase();
  yield* FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);
});
