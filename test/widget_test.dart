import 'package:flutter_test/flutter_test.dart';
import 'package:aether_weather/main.dart';

void main() {
  testWidgets('Aether Weather affiche son écran principal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AetherWeatherApp());

    expect(find.text('AETHER WEATHER'), findsOneWidget);
  });
}
