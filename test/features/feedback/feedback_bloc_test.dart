import 'package:blackbox_feedback/core/services/database_service.dart';
import 'package:blackbox_feedback/core/services/device_info_service.dart';
import 'package:blackbox_feedback/core/services/storage_service.dart';
import 'package:blackbox_feedback/features/feedback/bloc/feedback_bloc.dart';
import 'package:blackbox_feedback/features/feedback/bloc/feedback_event.dart';
import 'package:blackbox_feedback/features/feedback/bloc/feedback_state.dart';
import 'package:blackbox_feedback/features/feedback/models/feedback_entry.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDatabaseService extends Mock implements DatabaseService {}

class MockStorageService extends Mock implements StorageService {}

class MockDeviceInfoService extends Mock implements DeviceInfoService {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

void main() {
  late MockDatabaseService db;
  late MockStorageService storage;
  late MockDeviceInfoService deviceInfo;
  late MockFirebaseAuth auth;
  late MockUser owner;

  setUpAll(() {
    registerFallbackValue(
      FeedbackEntry(
        deviceOwnerName: '',
        deviceOwnerEmail: '',
        userName: '',
        userEmail: '',
        userContact: '',
        bugTitle: '',
        bugDescription: '',
        userDevice: '',
        mediaPaths: const [],
        createdAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    db = MockDatabaseService();
    storage = MockStorageService();
    deviceInfo = MockDeviceInfoService();
    auth = MockFirebaseAuth();
    owner = MockUser();

    when(() => owner.displayName).thenReturn('Device Owner');
    when(() => owner.email).thenReturn('owner@test.com');
  });

  blocTest<FeedbackBloc, FeedbackState>(
    'commits media to storage and inserts record into SQLite on SubmitFeedback',
    setUp: () {
      when(() => auth.currentUser).thenReturn(owner);
      when(() => storage.saveMediaToDownloads('/tmp/bug.png'))
          .thenAnswer((_) async => 'content://downloads/bug.png');
      when(() => deviceInfo.getDeviceSummary())
          .thenAnswer((_) async => 'SAMSUNG S24 | Android 15');
      when(() => db.insertFeedback(any())).thenAnswer((_) async => 1);
    },
    build: () => FeedbackBloc(
      databaseService: db,
      storageService: storage,
      deviceInfoService: deviceInfo,
      firebaseAuth: auth,
    ),
    act: (bloc) => bloc
      ..add(const UpdateUserDetails(
        name: 'Ravi',
        email: 'ravi@test.com',
        contact: '9999999999',
      ))
      ..add(const UpdateBugDetails(
        title: '[P0 CRIT] Crash on launch',
        description: 'Crashes immediately.',
      ))
      ..add(const AddMediaFile('/tmp/bug.png'))
      ..add(const SubmitFeedback()),
    verify: (_) {
      verify(() => storage.saveMediaToDownloads('/tmp/bug.png')).called(1);
      verify(() => db.insertFeedback(any())).called(1);
    },
    expect: () => [
      isA<FeedbackState>().having((s) => s.userName, 'userName', 'Ravi'),
      isA<FeedbackState>()
          .having((s) => s.bugTitle, 'bugTitle', '[P0 CRIT] Crash on launch'),
      isA<FeedbackState>()
          .having((s) => s.tempMediaPaths, 'media', ['/tmp/bug.png']),
      isA<FeedbackState>()
          .having((s) => s.status, 'status', FeedbackStatus.submitting),
      isA<FeedbackState>()
          .having((s) => s.status, 'status', FeedbackStatus.submitted),
    ],
  );

  blocTest<FeedbackBloc, FeedbackState>(
    'emits failure if owner session is missing during submission',
    setUp: () => when(() => auth.currentUser).thenReturn(null),
    build: () => FeedbackBloc(
      databaseService: db,
      storageService: storage,
      deviceInfoService: deviceInfo,
      firebaseAuth: auth,
    ),
    act: (bloc) => bloc.add(const SubmitFeedback()),
    expect: () => [
      isA<FeedbackState>()
          .having((s) => s.status, 'status', FeedbackStatus.submitting),
      isA<FeedbackState>()
          .having((s) => s.status, 'status', FeedbackStatus.failure),
    ],
  );
}
