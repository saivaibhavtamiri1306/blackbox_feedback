import 'package:blackbox_feedback/core/services/biometric_service.dart';
import 'package:blackbox_feedback/core/services/database_service.dart';
import 'package:blackbox_feedback/core/services/storage_service.dart';
import 'package:blackbox_feedback/features/export/bloc/export_bloc.dart';
import 'package:blackbox_feedback/features/export/bloc/export_event.dart';
import 'package:blackbox_feedback/features/export/bloc/export_state.dart';
import 'package:blackbox_feedback/features/feedback/models/feedback_entry.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDatabaseService extends Mock implements DatabaseService {}

class MockStorageService extends Mock implements StorageService {}

class MockBiometricService extends Mock implements BiometricService {}

void main() {
  late MockDatabaseService db;
  late MockStorageService storage;
  late MockBiometricService biometrics;

  final mockEntry = FeedbackEntry(
    id: 1,
    deviceOwnerName: 'Owner',
    deviceOwnerEmail: 'owner@test.com',
    userName: 'Priya',
    userEmail: 'priya@test.com',
    userContact: '9876543210',
    bugTitle: '[P3 LOW] Typo in footer',
    bugDescription: 'Missing space.',
    userDevice: 'Pixel 8 | Android 15',
    mediaPaths: const [],
    createdAt: DateTime(2026, 12, 14),
  );

  setUp(() {
    db = MockDatabaseService();
    storage = MockStorageService();
    biometrics = MockBiometricService();
  });

  blocTest<ExportBloc, ExportState>(
    'blocks export with actionable error when device has no PIN/biometric lock',
    setUp: () {
      when(() => db.getAllFeedbacks()).thenAnswer((_) async => [mockEntry]);
      when(() => biometrics.authenticateOwner())
          .thenAnswer((_) async => BiometricOutcome.notConfigured);
    },
    build: () => ExportBloc(
      databaseService: db,
      storageService: storage,
      biometricService: biometrics,
    ),
    act: (bloc) => bloc.add(const TriggerBiometricCsvExport('owner@test.com')),
    expect: () => [
      isA<ExportState>()
          .having((s) => s.status, 'status', ExportStatus.authenticating),
      isA<ExportState>()
          .having((s) => s.status, 'status', ExportStatus.failure)
          .having((s) => s.errorMessage, 'error', contains('screen lock PIN')),
    ],
  );

  blocTest<ExportBloc, ExportState>(
    'exports CSV, logs SHA-256 audit entry, and emits success after biometric pass',
    setUp: () {
      when(() => db.getAllFeedbacks()).thenAnswer((_) async => [mockEntry]);
      when(() => biometrics.authenticateOwner())
          .thenAnswer((_) async => BiometricOutcome.authenticated);
      when(() => storage.exportFeedbacksToCsv([mockEntry])).thenAnswer(
        (_) async => const CsvExportResult(
          fileName: 'feedback_export_123.csv',
          savedLocation: 'Downloads/FeedbackApp/feedback_export_123.csv',
          sha256Hash: 'a1b2c3d4e5f67890',
        ),
      );
      when(
        () => db.logExport(
          ownerEmail: any(named: 'ownerEmail'),
          recordCount: any(named: 'recordCount'),
          fileName: any(named: 'fileName'),
          sha256Hash: any(named: 'sha256Hash'),
        ),
      ).thenAnswer((_) async {});
      when(() => db.getRecentExports()).thenAnswer(
        (_) async => [
          {
            'record_count': 1,
            'file_name': 'feedback_export_123.csv',
            'sha256_hash': 'a1b2c3d4e5f67890',
          }
        ],
      );
    },
    build: () => ExportBloc(
      databaseService: db,
      storageService: storage,
      biometricService: biometrics,
    ),
    act: (bloc) => bloc.add(const TriggerBiometricCsvExport('owner@test.com')),
    expect: () => [
      isA<ExportState>()
          .having((s) => s.status, 'status', ExportStatus.authenticating),
      isA<ExportState>()
          .having((s) => s.status, 'status', ExportStatus.exporting),
      isA<ExportState>()
          .having((s) => s.status, 'status', ExportStatus.success)
          .having((s) => s.sha256Hash, 'hash', 'a1b2c3d4e5f67890')
          .having((s) => s.totalEntries, 'count', 1),
    ],
  );
}
