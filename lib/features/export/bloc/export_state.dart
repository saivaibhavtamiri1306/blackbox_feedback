import 'package:equatable/equatable.dart';

enum ExportStatus { idle, authenticating, exporting, success, failure }

class ExportState extends Equatable {
  final ExportStatus status;
  final int totalEntries;
  final String? savedFileName;
  final String? sha256Hash;
  final List<Map<String, dynamic>> recentExports;
  final String? errorMessage;

  const ExportState({
    this.status = ExportStatus.idle,
    this.totalEntries = 0,
    this.savedFileName,
    this.sha256Hash,
    this.recentExports = const [],
    this.errorMessage,
  });

  ExportState copyWith({
    ExportStatus? status,
    int? totalEntries,
    String? savedFileName,
    String? sha256Hash,
    List<Map<String, dynamic>>? recentExports,
    String? errorMessage,
  }) =>
      ExportState(
        status: status ?? this.status,
        totalEntries: totalEntries ?? this.totalEntries,
        savedFileName: savedFileName ?? this.savedFileName,
        sha256Hash: sha256Hash ?? this.sha256Hash,
        recentExports: recentExports ?? this.recentExports,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        totalEntries,
        savedFileName,
        sha256Hash,
        recentExports,
        errorMessage,
      ];
}
