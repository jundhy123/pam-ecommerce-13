
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_ecommerce_mobile/app.dart';

void main() {
  testWidgets('WFASH app can be created', (WidgetTester tester) async {
    await tester.pumpWidget(const WfashApp());

    expect(find.byType(WfashApp), findsOneWidget);
  });
}
