import 'package:equatable/equatable.dart';

enum FeedbackStatus { editing, submitting, submitted, failure }

class FeedbackState extends Equatable {
  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final List<String> tempMediaPaths;
  final FeedbackStatus status;
  final String? errorMessage;

  const FeedbackState({
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.bugTitle = '',
    this.bugDescription = '',
    this.tempMediaPaths = const [],
    this.status = FeedbackStatus.editing,
    this.errorMessage,
  });

  FeedbackState copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    List<String>? tempMediaPaths,
    FeedbackStatus? status,
    String? errorMessage,
  }) {
    return FeedbackState(
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      tempMediaPaths: tempMediaPaths ?? this.tempMediaPaths,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        tempMediaPaths,
        status,
        errorMessage,
      ];
}
