import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/transitions/page_transitions.dart';
import 'package:randeups/design_system/tokens/app_animations.dart';

void main() {
  group('Page Transitions', () {
    testWidgets('SlidePageTransition should navigate to new page',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    SlidePageTransition(
                      page: const Scaffold(
                        body: Text('New Page'),
                      ),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      // Tap the button to navigate
      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      // Verify the new page is displayed
      expect(find.text('New Page'), findsOneWidget);
    });

    testWidgets('FadePageTransition should navigate to new page',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    FadePageTransition(
                      page: const Scaffold(
                        body: Text('Fade Page'),
                      ),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      expect(find.text('Fade Page'), findsOneWidget);
    });

    testWidgets('ScalePageTransition should navigate to new page',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    ScalePageTransition(
                      page: const Scaffold(
                        body: Text('Scale Page'),
                      ),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      expect(find.text('Scale Page'), findsOneWidget);
    });

    testWidgets('CustomPageTransitionsBuilder should work in theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: CustomPageTransitionsBuilder(),
                TargetPlatform.iOS: CustomPageTransitionsBuilder(),
              },
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const Scaffold(
                        body: Text('New Page'),
                      ),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Navigate'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('New Page'), findsOneWidget);
    });

    test('Transition durations should use design system constants', () {
      final slideTransition = SlidePageTransition(
        page: const Scaffold(body: Text('Test')),
      );

      expect(
        slideTransition.transitionDuration,
        equals(AppAnimations.pageTransition),
      );
      expect(
        slideTransition.reverseTransitionDuration,
        equals(AppAnimations.pageTransition),
      );
    });

    test('Fade transition should use correct duration', () {
      final fadeTransition = FadePageTransition(
        page: const Scaffold(body: Text('Test')),
      );

      expect(
        fadeTransition.transitionDuration,
        equals(AppAnimations.fadeIn),
      );
    });

    test('Scale transition should use correct duration', () {
      final scaleTransition = ScalePageTransition(
        page: const Scaffold(body: Text('Test')),
      );

      expect(
        scaleTransition.transitionDuration,
        equals(AppAnimations.normal),
      );
    });
  });
}
