import 'package:blackbox_feedback/features/feedback/models/feedback_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedbackEntry', () {
    final sample = FeedbackEntry(
      id: 1,
      deviceOwnerName: 'Sai Vaibhav',
      deviceOwnerEmail: 'owner@remotewizard.com',
      userName: 'Ananya',
      userEmail: 'ananya@example.com',
      userContact: '+91 9876543210',
      bugTitle: '[P1 HIGH] Checkout button frozen',
      bugDescription: 'Tapping Pay Now does nothing on Android 15.',
      userDevice: 'GOOGLE Pixel 8 | Android 15 (SDK 35)',
      mediaPaths: const ['content://media/external/downloads/101'],
      createdAt: DateTime.parse('2026-12-14T10:00:00.000Z'),
    );

    test('round-trips SQLite map serialization accurately', () {
      final restored = FeedbackEntry.fromMap(sample.toMap());
      expect(restored, equals(sample));
    });

    test('maps to exact 5 required CSV columns', () {
      final row = sample.toCsvRow();
      expect(row.length, 5);
      expect(row[0], 'Sai Vaibhav (owner@remotewizard.com)');
      expect(row[1], 'Ananya | ananya@example.com | +91 9876543210');
      expect(row[2], '[P1 HIGH] Checkout button frozen');
      expect(row[3], 'GOOGLE Pixel 8 | Android 15 (SDK 35)');
      expect(row[4], contains('content://media/external/downloads/101'));
    });

    test('neutralizes CSV formula injection payloads', () {
      expect(FeedbackEntry.sanitizeCsvCell('=CMD("calc")'), "'=CMD(\"calc\")");
      expect(FeedbackEntry.sanitizeCsvCell('+SUM(A1:A5)'), "'+SUM(A1:A5)");
      expect(
        FeedbackEntry.sanitizeCsvCell('@HYPERLINK("x")'),
        "'@HYPERLINK(\"x\")",
      );
      expect(
        FeedbackEntry.sanitizeCsvCell('Normal bug text'),
        'Normal bug text',
      );
    });
  });
}
