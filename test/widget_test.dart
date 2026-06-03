import 'package:flutter_test/flutter_test.dart';
import 'package:trufi_track/main.dart';

void main() {
  testWidgets('TrufiTrack app starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const TrufiTrackApp());
    // Verify the splash screen loads with the app name
    expect(find.text('TrufiTrack'), findsOneWidget);
  });
}
