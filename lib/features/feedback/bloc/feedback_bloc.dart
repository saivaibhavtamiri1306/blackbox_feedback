import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/database_service.dart';
import '../../../core/services/device_info_service.dart';
import '../../../core/services/storage_service.dart';
import '../models/feedback_entry.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final DatabaseService databaseService;
  final StorageService storageService;
  final DeviceInfoService deviceInfoService;
  final FirebaseAuth firebaseAuth;

  FeedbackBloc({
    required this.databaseService,
    required this.storageService,
    required this.deviceInfoService,
    required this.firebaseAuth,
  }) : super(const FeedbackState()) {
    on<UpdateUserDetails>((event, emit) {
      emit(state.copyWith(
        userName: event.name.trim(),
        userEmail: event.email.trim(),
        userContact: event.contact.trim(),
      ));
    });

    on<UpdateBugDetails>((event, emit) {
      emit(state.copyWith(
        bugTitle: event.title.trim(),
        bugDescription: event.description.trim(),
      ));
    });

    on<AddMediaFile>((event, emit) {
      emit(state.copyWith(
        tempMediaPaths: [...state.tempMediaPaths, event.localFilePath],
      ));
    });

    on<RemoveMediaFile>((event, emit) {
      emit(state.copyWith(
        tempMediaPaths: state.tempMediaPaths
            .where((p) => p != event.localFilePath)
            .toList(),
      ));
    });

    on<SubmitFeedback>(_onSubmitFeedback);

    on<ResetFeedbackForm>((event, emit) {
      emit(const FeedbackState());
    });
  }

  Future<void> _onSubmitFeedback(
    SubmitFeedback event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(state.copyWith(status: FeedbackStatus.submitting));
    try {
      final owner = firebaseAuth.currentUser;
      if (owner == null) {
        throw Exception('Device owner not authenticated.');
      }

      // 1. Save attached media into Scoped Storage (Downloads/FeedbackApp/Media)
      final savedMediaUris = <String>[];
      for (final tempPath in state.tempMediaPaths) {
        final savedUri = await storageService.saveMediaToDownloads(tempPath);
        if (savedUri != null) {
          savedMediaUris.add(savedUri);
        }
      }

      // 2. Auto-detect device model & OS telemetry
      final deviceInfo = await deviceInfoService.getDeviceSummary();

      // 3. Persist entry in SQLite WAL database
      final entry = FeedbackEntry(
        deviceOwnerName: owner.displayName ?? 'Owner',
        deviceOwnerEmail: owner.email ?? 'unknown',
        userName: state.userName,
        userEmail: state.userEmail,
        userContact: state.userContact,
        bugTitle: state.bugTitle,
        bugDescription: state.bugDescription,
        userDevice: deviceInfo,
        mediaPaths: savedMediaUris,
        createdAt: DateTime.now(),
      );

      await databaseService.insertFeedback(entry);
      emit(state.copyWith(status: FeedbackStatus.submitted));
    } catch (e) {
      emit(state.copyWith(
        status: FeedbackStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
