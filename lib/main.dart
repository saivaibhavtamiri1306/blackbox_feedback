import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_store_plus/media_store_plus.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
// If you run `flutterfire configure`, uncomment the line below and pass
// `options: DefaultFirebaseOptions.currentPlatform` to Firebase.initializeApp():
// import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Crisp light status bar icons for the obsidian dark canvas
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  ));

  // On Android, reads android/app/google-services.json automatically.
  await Firebase.initializeApp();

  // Guard Android-only Scoped Storage initialization
  if (!kIsWeb && Platform.isAndroid) {
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = 'FeedbackApp';
  }

  await initServiceLocator();
  runApp(const FeedbackApp());
}
