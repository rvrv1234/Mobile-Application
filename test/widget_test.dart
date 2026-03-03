import 'package:flutter_test/flutter_test.dart';
import 'package:tourist_app/main.dart';

void main() {
  testWidgets('App should load home page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TouristApp());

    // Verify that our welcome text is present.
    expect(find.text('Explore Sri Lanka'), findsOneWidget);
  });
}