import 'package:flutter_test/flutter_test.dart';
import 'package:gift_store/main.dart';

void main() {
  testWidgets('Gift Store app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GiftStoreApp());
    expect(find.text('Gift Store'), findsOneWidget);
  });
}
