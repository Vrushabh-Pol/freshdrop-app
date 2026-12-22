import 'package:flutter_test/flutter_test.dart';
import 'package:freshdrop_app/core/app_state.dart';
import 'package:freshdrop_app/main.dart';

void main() {
  testWidgets('FreshDrop boots cleanly', (tester) async {
    final state = AppState();
    await tester.pumpWidget(FreshDropApp(state: state));
    expect(find.text('FreshDrop'), findsOneWidget);
  });
}
