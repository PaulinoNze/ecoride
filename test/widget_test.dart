// EcoRide widget smoke test.
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoride/main.dart';

void main() {
  testWidgets('App boots without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoRideApp());
    // If we get here the widget tree initialized successfully.
    expect(find.byType(EcoRideApp), findsOneWidget);
  });
}
