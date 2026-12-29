import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/demo_repository.dart';
import 'data/firebase_repository.dart';
import 'data/logging_repository.dart';
import 'data/repository.dart';
import 'firebase_options.dart';

/// `flutter run --dart-define=DEMO=true` starts with sample data.
const _demo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final prefs = await SharedPreferences.getInstance();
  final version = (await PackageInfo.fromPlatform()).version;

  Repository? repo;
  if (_demo) {
    repo = DemoRepository();
  } else {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      repo = FirebaseRepository();
    } on UnsupportedError catch (e) {
      // Not configured for this platform: SolarApp explains what to do.
      debugPrint('Firebase not configured: $e');
    }
  }
  // The logs contain customer details, so they stay out of release builds.
  if (kDebugMode && repo != null) repo = LoggingRepository(repo);
  runApp(SolarApp(repo: repo, prefs: prefs, version: version));
}
