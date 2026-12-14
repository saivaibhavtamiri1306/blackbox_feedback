import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/biometric_service.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/storage_service.dart';
import 'export_event.dart';
import 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  final DatabaseService databaseService;
  final StorageService storageService;
  final BiometricService biometricService;

  ExportBloc({
    required this.databaseService,
    required this.storageService,
    required this.biometricService,
  }) : super(const ExportState()) {
    on<LoadExportOverview>((event, emit) async {
      final count = await databaseService.getFeedbackCount();
      final logs = await databaseService.getRecentExports();
      emit(state.copyWith(
        status: ExportStatus.idle,
        totalEntries: count,
        recentExports: logs,
      ));
    });

    on<TriggerBiometricCsvExport>((event, emit) async {
      final entries = await databaseService.getAllFeedbacks();
      if (entries.isEmpty) {
        emit(state.copyWith(
          status: ExportStatus.failure,
          errorMessage: 'No feedback records available to export yet.',
        ));
        return;
      }

      emit(state.copyWith(status: ExportStatus.authenticating));
      final outcome = await biometricService.authenticateOwner();

      if (outcome != BiometricOutcome.authenticated) {
        final message = switch (outcome) {
          BiometricOutcome.notConfigured =>
            'Enable a screen lock PIN or fingerprint in device Settings to export.',
          BiometricOutcome.lockedOut =>
            'Too many failed attempts. Unlock using your device PIN and retry.',
          BiometricOutcome.cancelled => 'Authentication cancelled.',
          _ => 'Biometric verification failed. Please try again.',
        };
        emit(state.copyWith(
          status: ExportStatus.failure,
          errorMessage: message,
        ));
        return;
      }

      emit(state.copyWith(status: ExportStatus.exporting));
      try {
        final result = await storageService.exportFeedbacksToCsv(entries);

        await databaseService.logExport(
          ownerEmail: event.ownerEmail,
          recordCount: entries.length,
          fileName: result.fileName,
          sha256Hash: result.sha256Hash,
        );

        final logs = await databaseService.getRecentExports();
        emit(state.copyWith(
          status: ExportStatus.success,
          totalEntries: entries.length,
          savedFileName: result.savedLocation,
          sha256Hash: result.sha256Hash,
          recentExports: logs,
        ));
      } catch (e) {
        emit(state.copyWith(
          status: ExportStatus.failure,
          errorMessage: 'Export failed: $e',
        ));
      }
    });
  }
}
