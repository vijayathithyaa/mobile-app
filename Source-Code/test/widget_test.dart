import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fresher_forge/app.dart';

void main() {
  testWidgets('FresherForge renders navigation shell and home dashboard',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FresherForgeApp(),
      ),
    );

    expect(find.text('FresherForge'), findsOneWidget);
    expect(find.text("Most early-career slips aren't technical."), findsOneWidget);

    // Quick cards on the home dashboard
    expect(find.text('Situation Guides'), findsWidgets);
    expect(find.text("Do/Don't Lists"), findsOneWidget);
    expect(find.text('Quizzes'), findsWidgets);
    expect(find.text('Self-Checks'), findsOneWidget);

    // Core bottom navigation labels
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Guides'), findsOneWidget);
    expect(find.text("Do/Don't"), findsOneWidget);
    expect(find.text('Checks'), findsOneWidget);
  });

  testWidgets('Tapping quick card navigates to the matching destination',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FresherForgeApp(),
      ),
    );

    await tester.tap(find.text("Do/Don't Lists"));
    await tester.pumpAndSettle();

    expect(find.text('Back to Home dashboard'), findsOneWidget);
  });

  testWidgets('Bookmarking a mistake updates the saved counter',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FresherForgeApp(),
      ),
    );

    expect(find.text('0/6 saved'), findsOneWidget);

    final bookmarkButton = find.byIcon(Icons.bookmark_border_rounded).first;
    await tester.scrollUntilVisible(
      bookmarkButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(bookmarkButton);
    await tester.pump();

    expect(find.text('1/6 saved'), findsOneWidget);
  });
}
