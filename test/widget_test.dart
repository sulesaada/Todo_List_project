import 'package:flutter_test/flutter_test.dart';
import 'package:hive_app/main.dart'; // Ensure 'hive_app' matches your pubspec.yaml name

void main() {
  testWidgets('App should load', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app starts (adjust this to match text on your TaskScreen)
    expect(find.text('TODO LIST'), findsOneWidget);
  });
}