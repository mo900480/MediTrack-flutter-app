import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack/main.dart';

void main() {
  testWidgets('missing Firebase setup is explained without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediTrackApp(firebaseError: 'Firebase is not configured'),
    );

    expect(find.text('Connect your Firebase project'), findsOneWidget);
    expect(find.textContaining('flutterfire configure'), findsOneWidget);
  });
}
