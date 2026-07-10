
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:school_rfid_system/app.dart';
import 'package:school_rfid_system/core/di/injection.dart';

// ── Firebase (uncomment when configured) ────────────────
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase init ──────────────────────────────────────
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  // ── Lock orientation to portrait ───────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── System UI overlay style ────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor:          Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor:Color(0xFF0A0F1E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // ── Dependency injection ───────────────────────────────
  await setupDependencies();

  // ── Run app ─────────────────────────────────────────────
  runApp(const EduGuardApp());
}
