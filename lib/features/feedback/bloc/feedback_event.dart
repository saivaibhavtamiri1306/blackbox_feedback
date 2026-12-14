import 'package:equatable/equatable.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

class UpdateUserDetails extends FeedbackEvent {
  final String name;
  final String email;
  final String contact;

  const UpdateUserDetails({
    required this.name,
    required this.email,
    required this.contact,
  });

  @override
  List<Object?> get props => [name, email, contact];
}

class UpdateBugDetails extends FeedbackEvent {
  final String title;
  final String description;

  const UpdateBugDetails({
    required this.title,
    required this.description,
  });

  @override
  List<Object?> get props => [title, description];
}

class AddMediaFile extends FeedbackEvent {
  final String localFilePath;
  const AddMediaFile(this.localFilePath);

  @override
  List<Object?> get props => [localFilePath];
}

class RemoveMediaFile extends FeedbackEvent {
  final String localFilePath;
  const RemoveMediaFile(this.localFilePath);

  @override
  List<Object?> get props => [localFilePath];
}

class SubmitFeedback extends FeedbackEvent {
  const SubmitFeedback();
}

class ResetFeedbackForm extends FeedbackEvent {
  const ResetFeedbackForm();
}
