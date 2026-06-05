import 'package:flutter_test/flutter_test.dart';
import 'package:school_driver_app/main.dart';

void main() {
  testWidgets('DriverApp mount smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DriverApp());
  });
}
