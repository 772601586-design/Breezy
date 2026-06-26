import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:breezy/main.dart';

void main() {
  testWidgets('opens the letter editor and saves text', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byKey(const Key('water-bottle')), findsOneWidget);
    expect(find.byKey(const Key('letter-input')), findsNothing);

    await tester.tap(find.byKey(const Key('water-bottle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byKey(const Key('letter-input')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('letter-input')), 'sea note');
    await tester.tap(find.byKey(const Key('save-letter')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byKey(const Key('letter-input')), findsNothing);
    expect(find.byKey(const Key('water-bottle')), findsOneWidget);
  });
}
