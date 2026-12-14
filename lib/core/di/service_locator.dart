import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/export/bloc/export_bloc.dart';
import '../../features/feedback/bloc/feedback_bloc.dart';
import '../services/biometric_service.dart';
import '../services/database_service.dart';
import '../services/device_info_service.dart';
import '../services/storage_service.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // External SDKs
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // Core Infrastructure Services
  sl.registerLazySingleton<DatabaseService>(() => DatabaseService());
  sl.registerLazySingleton<StorageService>(() => StorageService());
  sl.registerLazySingleton<BiometricService>(() => BiometricService());
  sl.registerLazySingleton<DeviceInfoService>(() => DeviceInfoService());

  // BLoCs
  sl.registerFactory(
    () => AuthBloc(
      firebaseAuth: sl(),
      googleSignIn: sl(),
    ),
  );
  sl.registerFactory(
    () => FeedbackBloc(
      databaseService: sl(),
      storageService: sl(),
      deviceInfoService: sl(),
      firebaseAuth: sl(),
    ),
  );
  sl.registerFactory(
    () => ExportBloc(
      databaseService: sl(),
      storageService: sl(),
      biometricService: sl(),
    ),
  );
}
