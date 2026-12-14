import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack/services/notification_service.dart';

void main() {
  test('notification identifiers are stable and based on document IDs', () {
    final first =
        NotificationService.notificationIdForDocument('firestore-id-1');

    expect(
      NotificationService.notificationIdForDocument('firestore-id-1'),
      first,
    );
    expect(
      NotificationService.notificationIdForDocument('firestore-id-2'),
      isNot(first),
    );
    expect(
      () => NotificationService.notificationIdForDocument(''),
      throwsArgumentError,
    );
  });
}
