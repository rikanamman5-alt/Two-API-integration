import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('QuizMaster'), findsOneWidget);
    expect(find.text('Take a Quiz'), findsOneWidget);
    expect(find.text('Browse Images'), findsOneWidget);
    expect(find.text('Quiz History'), findsOneWidget);
  });
}
