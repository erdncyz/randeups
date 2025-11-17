import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/components/buttons/buttons.dart';
import 'package:randeups/design_system/theme/app_theme.dart';

void main() {
  group('Button Components Tests', () {
    testWidgets('PrimaryButton renders correctly in light theme',
        (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'Test Button',
                onPressed: () => wasPressed = true,
              ),
            ),
          ),
        ),
      );

      // Verify button is rendered
      expect(find.text('Test Button'), findsOneWidget);
      expect(find.byType(PrimaryButton), findsOneWidget);

      // Tap the button
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(wasPressed, true);
    });

    testWidgets('PrimaryButton renders correctly in dark theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'Test Button',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Verify button is rendered
      expect(find.text('Test Button'), findsOneWidget);
      expect(find.byType(PrimaryButton), findsOneWidget);
    });

    testWidgets('PrimaryButton shows loading state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'Loading',
                isLoading: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Verify loading indicator is shown
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading'), findsOneWidget);
    });

    testWidgets('PrimaryButton shows disabled state', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'Disabled',
                isDisabled: true,
                onPressed: () => wasPressed = true,
              ),
            ),
          ),
        ),
      );

      // Verify button is rendered
      expect(find.text('Disabled'), findsOneWidget);

      // Try to tap the button
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();

      // Verify callback was NOT called
      expect(wasPressed, false);
    });

    testWidgets('PrimaryButton with icon renders correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'With Icon',
                icon: Icons.add,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Verify button and icon are rendered
      expect(find.text('With Icon'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('SecondaryButton renders correctly in light theme',
        (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: SecondaryButton(
                text: 'Secondary',
                onPressed: () => wasPressed = true,
              ),
            ),
          ),
        ),
      );

      // Verify button is rendered
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.byType(SecondaryButton), findsOneWidget);

      // Tap the button
      await tester.tap(find.byType(SecondaryButton));
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(wasPressed, true);
    });

    testWidgets('SecondaryButton renders correctly in dark theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: SecondaryButton(
                text: 'Secondary',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Verify button is rendered
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.byType(SecondaryButton), findsOneWidget);
    });

    testWidgets('IconButtonWidget renders correctly', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: IconButtonWidget(
                icon: Icons.settings,
                onPressed: () => wasPressed = true,
              ),
            ),
          ),
        ),
      );

      // Verify icon button is rendered
      expect(find.byIcon(Icons.settings), findsOneWidget);
      expect(find.byType(IconButtonWidget), findsOneWidget);

      // Tap the button
      await tester.tap(find.byType(IconButtonWidget));
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(wasPressed, true);
    });

    testWidgets('IconButtonWidget has minimum 44x44 touch target',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: IconButtonWidget(
                icon: Icons.settings,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Find the button container
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(IconButtonWidget),
          matching: find.byType(Container),
        ).first,
      );

      // Verify minimum touch target size
      expect(container.constraints?.minWidth ?? 0, greaterThanOrEqualTo(44));
      expect(container.constraints?.minHeight ?? 0, greaterThanOrEqualTo(44));
    });

    testWidgets('IconButtonWidget with tooltip shows tooltip',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: IconButtonWidget(
                icon: Icons.settings,
                tooltip: 'Settings',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Verify tooltip widget exists
      expect(find.byType(Tooltip), findsOneWidget);
    });
  });
}
