import 'package:equatable/equatable.dart';

abstract class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

class LoadExportOverview extends ExportEvent {
  const LoadExportOverview();
}

class TriggerBiometricCsvExport extends ExportEvent {
  final String ownerEmail;
  const TriggerBiometricCsvExport(this.ownerEmail);

  @override
  List<Object?> get props => [ownerEmail];
}
