import 'package:flutter_test/flutter_test.dart';
import 'package:toyshop_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ToyShopApp());
    // Cuma cek apakah app bisa dibangun tanpa error
    expect(find.byType(ToyShopApp), findsOneWidget);
  });
}