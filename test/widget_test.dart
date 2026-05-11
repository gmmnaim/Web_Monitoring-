import 'package:flutter_test/flutter_test.dart';

import 'package:webview_loading/main.dart';

void main() {
  testWidgets('shows URL input page when no saved URL exists', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialUrl: null));

    expect(find.text('TV Web Launcher'), findsOneWidget);
    expect(find.text('Website URL'), findsOneWidget);
    expect(find.text(defaultUrl), findsOneWidget);
  });
}
