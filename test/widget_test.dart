import 'package:flutter_test/flutter_test.dart';

import 'package:mymovies/main.dart';

void main() {
  testWidgets('App starts on the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyMoviesApp());
    await tester.pump();

    expect(find.text('MYMOVIES'), findsOneWidget);
  });
}
