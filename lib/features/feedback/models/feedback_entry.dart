import 'dart:convert';

import 'package:equatable/equatable.dart';

class FeedbackEntry extends Equatable {
  final int? id;
  final String deviceOwnerName;
  final String deviceOwnerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final String userDevice;
  final List<String> mediaPaths;
  final DateTime createdAt;

  const FeedbackEntry({
    this.id,
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.bugTitle,
    required this.bugDescription,
    required this.userDevice,
    required this.mediaPaths,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'device_owner_name': deviceOwnerName,
        'device_owner_email': deviceOwnerEmail,
        'user_name': userName,
        'user_email': userEmail,
        'user_contact': userContact,
        'bug_title': bugTitle,
        'bug_description': bugDescription,
        'user_device': userDevice,
        'media_paths': jsonEncode(mediaPaths),
        'created_at': createdAt.toIso8601String(),
      };

  factory FeedbackEntry.fromMap(Map<String, dynamic> map) => FeedbackEntry(
        id: map['id'] as int?,
        deviceOwnerName: map['device_owner_name'] as String,
        deviceOwnerEmail: map['device_owner_email'] as String,
        userName: map['user_name'] as String,
        userEmail: map['user_email'] as String,
        userContact: map['user_contact'] as String,
        bugTitle: map['bug_title'] as String,
        bugDescription: map['bug_description'] as String,
        userDevice: map['user_device'] as String,
        mediaPaths:
            List<String>.from(jsonDecode(map['media_paths'] as String) as List),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  /// Neutralizes Excel/Google Sheets CSV formula injection (=, +, -, @).
  static String sanitizeCsvCell(String value) {
    final trimmed = value.trimLeft();
    if (trimmed.isNotEmpty && const ['=', '+', '-', '@'].contains(trimmed[0])) {
      return "'$value";
    }
    return value;
  }

  /// Maps directly to the 5 required CSV columns.
  List<String> toCsvRow() => [
        sanitizeCsvCell('$deviceOwnerName ($deviceOwnerEmail)'),
        sanitizeCsvCell('$userName | $userEmail | $userContact'),
        sanitizeCsvCell(bugTitle),
        sanitizeCsvCell(userDevice),
        sanitizeCsvCell(
          '$bugDescription\nMedia: ${mediaPaths.isEmpty ? "None" : mediaPaths.join(", ")}',
        ),
      ];

  @override
  List<Object?> get props => [
        id,
        deviceOwnerName,
        deviceOwnerEmail,
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        userDevice,
        mediaPaths,
        createdAt,
      ];
}
