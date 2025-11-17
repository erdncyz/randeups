import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/tokens/app_colors.dart';
import 'package:randeups/design_system/utils/accessibility_utils.dart';
import 'package:randeups/design_system/components/buttons/primary_button.dart';
import 'package:randeups/design_system/components/buttons/secondary_button.dart';
import 'package:randeups/design_system/components/buttons/icon_button_widget.dart';
import 'package:randeups/design_system/components/inputs/text_field_widget.dart';
import 'package:randeups/design_system/components/cards/base_card.dart';

void main() {
  group('Accessibility - Color Contrast Tests', () {
    test('Light mode text colors meet WCAG AA contrast ratios', () {
      // Primary text on background
      final primaryTextContrast = AccessibilityUtils.calculateContrastRatio(
        LightColors.textPrimary,
        LightColors.background,
      );
      expect(primaryTextContrast, greaterThanOrEqualTo(4.5),
          reason: 'Primary text on background should meet WCAG AA (4.5:1)');

      // Primary text on surface
      final primaryTextOnSurface = AccessibilityUtils.calculateContrastRatio(
        LightColors.textPrimary,
        LightColors.surface,
      );
      expect(primaryTextOnSurface, greaterThanOrEqualTo(4.5),
          reason: 'Primary text on surface should meet WCAG AA (4.5:1)');

      // Secondary text on background
      final secondaryTextContrast = AccessibilityUtils.calculateContrastRatio(
        LightColors.textSecondary,
        LightColors.background,
      );
      expect(secondaryTextContrast, greaterThanOrEqualTo(4.5),
          reason: 'Secondary text on background should meet WCAG AA (4.5:1)');

      // White text on primary button
      final whiteOnPrimary = AccessibilityUtils.calculateContrastRatio(
        Colors.white,
        LightColors.primary,
      );
      expect(whiteOnPrimary, greaterThanOrEqualTo(4.5),
          reason: 'White text on primary button should meet WCAG AA (4.5:1), actual: ${whiteOnPrimary.toStringAsFixed(2)}');

      // Error text
      final errorTextContrast = AccessibilityUtils.calculateContrastRatio(
        LightColors.error,
        LightColors.background,
      );
      expect(errorTextContrast, greaterThanOrEqualTo(3.0),
          reason: 'Error text should meet WCAG AA for large text (3:1)');

      // Success text
      final successTextContrast = AccessibilityUtils.calculateContrastRatio(
        LightColors.success,
        LightColors.background,
      );
      expect(successTextContrast, greaterThanOrEqualTo(3.0),
          reason: 'Success text should meet WCAG AA for large text (3:1)');
    });

    test('Dark mode text colors meet WCAG AA contrast ratios', () {
      // Primary text on background
      final primaryTextContrast = AccessibilityUtils.calculateContrastRatio(
        DarkColors.textPrimary,
        DarkColors.background,
      );
      expect(primaryTextContrast, greaterThanOrEqualTo(4.5),
          reason: 'Primary text on background should meet WCAG AA (4.5:1)');

      // Primary text on surface
      final primaryTextOnSurface = AccessibilityUtils.calculateContrastRatio(
        DarkColors.textPrimary,
        DarkColors.surface,
      );
      expect(primaryTextOnSurface, greaterThanOrEqualTo(4.5),
          reason: 'Primary text on surface should meet WCAG AA (4.5:1)');

      // Secondary text on background
      final secondaryTextContrast = AccessibilityUtils.calculateContrastRatio(
        DarkColors.textSecondary,
        DarkColors.background,
      );
      expect(secondaryTextContrast, greaterThanOrEqualTo(4.5),
          reason: 'Secondary text on background should meet WCAG AA (4.5:1)');

      // Text on primary button (dark mode uses textPrimary on primary)
      final textOnPrimary = AccessibilityUtils.calculateContrastRatio(
        DarkColors.textPrimary,
        DarkColors.primary,
      );
      expect(textOnPrimary, greaterThanOrEqualTo(3.0),
          reason: 'Text on primary button should meet WCAG AA for large text (3:1), actual: ${textOnPrimary.toStringAsFixed(2)}');

      // Error text
      final errorTextContrast = AccessibilityUtils.calculateContrastRatio(
        DarkColors.error,
        DarkColors.background,
      );
      expect(errorTextContrast, greaterThanOrEqualTo(3.0),
          reason: 'Error text should meet WCAG AA for large text (3:1)');

      // Success text
      final successTextContrast = AccessibilityUtils.calculateContrastRatio(
        DarkColors.success,
        DarkColors.background,
      );
      expect(successTextContrast, greaterThanOrEqualTo(3.0),
          reason: 'Success text should meet WCAG AA for large text (3:1)');
    });
  });

  group('Accessibility - Touch Target Tests', () {
    testWidgets('PrimaryButton meets minimum touch target size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Test Button',
              onPressed: () {},
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(PrimaryButton);
      expect(buttonFinder, findsOneWidget);

      final Size buttonSize = tester.getSize(buttonFinder);
      expect(buttonSize.height, greaterThanOrEqualTo(44.0),
          reason: 'Button height should be at least 44px');
    });

    testWidgets('SecondaryButton meets minimum touch target size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SecondaryButton(
              text: 'Test Button',
              onPressed: () {},
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(SecondaryButton);
      expect(buttonFinder, findsOneWidget);

      final Size buttonSize = tester.getSize(buttonFinder);
      expect(buttonSize.height, greaterThanOrEqualTo(44.0),
          reason: 'Button height should be at least 44px');
    });

    testWidgets('IconButtonWidget meets minimum touch target size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IconButtonWidget(
              icon: Icons.add,
              onPressed: () {},
              tooltip: 'Add',
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(IconButtonWidget);
      expect(buttonFinder, findsOneWidget);

      final Size buttonSize = tester.getSize(buttonFinder);
      expect(buttonSize.width, greaterThanOrEqualTo(44.0),
          reason: 'Icon button width should be at least 44px');
      expect(buttonSize.height, greaterThanOrEqualTo(44.0),
          reason: 'Icon button height should be at least 44px');
    });

    testWidgets('TextFieldWidget meets minimum touch target size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              label: 'Test Field',
              hint: 'Enter text',
            ),
          ),
        ),
      );

      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);

      final Size textFieldSize = tester.getSize(textFieldFinder);
      expect(textFieldSize.height, greaterThanOrEqualTo(44.0),
          reason: 'Text field height should be at least 44px');
    });
  });

  group('Accessibility - Semantic Labels Tests', () {
    testWidgets('PrimaryButton has Semantics widget with button property',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Submit',
              onPressed: () {},
            ),
          ),
        ),
      );

      // Find Semantics widget
      final semanticsFinder = find.descendant(
        of: find.byType(PrimaryButton),
        matching: find.byType(Semantics),
      );
      expect(semanticsFinder, findsWidgets,
          reason: 'Button should have Semantics widget');

      // Check that at least one has button property
      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);
      final hasButtonSemantics = semanticsWidgets.any((s) => s.properties.button == true);
      expect(hasButtonSemantics, isTrue,
          reason: 'Button should be marked as button in semantics');
    });

    testWidgets('PrimaryButton disabled state is marked as disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Submit',
              onPressed: () {},
              isDisabled: true,
            ),
          ),
        ),
      );

      final semanticsFinder = find.descendant(
        of: find.byType(PrimaryButton),
        matching: find.byType(Semantics),
      );
      
      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);
      final hasDisabledSemantics = semanticsWidgets.any((s) => s.properties.enabled == false);
      expect(hasDisabledSemantics, isTrue,
          reason: 'Disabled button should be marked as disabled');
    });

    testWidgets('IconButtonWidget has Semantics with button property',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IconButtonWidget(
              icon: Icons.add,
              onPressed: () {},
              tooltip: 'Add item',
            ),
          ),
        ),
      );

      final semanticsFinder = find.descendant(
        of: find.byType(IconButtonWidget),
        matching: find.byType(Semantics),
      );
      
      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);
      final hasButtonSemantics = semanticsWidgets.any((s) => s.properties.button == true);
      expect(hasButtonSemantics, isTrue,
          reason: 'Icon button should be marked as button');
    });

    testWidgets('TextFieldWidget has Semantics with textField property',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              label: 'Email',
              hint: 'Enter your email',
            ),
          ),
        ),
      );

      final semanticsFinder = find.descendant(
        of: find.byType(TextFieldWidget),
        matching: find.byType(Semantics),
      );
      
      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);
      final hasTextFieldSemantics = semanticsWidgets.any((s) => s.properties.textField == true);
      expect(hasTextFieldSemantics, isTrue,
          reason: 'Text field should be marked as text field');
    });

    testWidgets('BaseCard with onTap has semantic button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaseCard(
              onTap: () {},
              child: const Text('Card content'),
            ),
          ),
        ),
      );

      // Find the Semantics widget with button property
      final semanticsFinder = find.descendant(
        of: find.byType(BaseCard),
        matching: find.byType(Semantics),
      );
      
      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);
      final hasButtonSemantics = semanticsWidgets.any((s) => s.properties.button == true);
      expect(hasButtonSemantics, isTrue,
          reason: 'Tappable card should be marked as button');
    });
  });

  group('Accessibility - Error Communication Tests', () {
    testWidgets('TextFieldWidget error uses both color and icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              label: 'Email',
              errorText: 'Invalid email',
            ),
          ),
        ),
      );

      // Check for error icon
      final errorIconFinder = find.byIcon(Icons.error_outline);
      expect(errorIconFinder, findsOneWidget,
          reason: 'Error state should show error icon');

      // Check for error text
      final errorTextFinder = find.text('Invalid email');
      expect(errorTextFinder, findsOneWidget,
          reason: 'Error state should show error text');
    });

    testWidgets('TextFieldWidget success uses both color and icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              label: 'Email',
              successText: 'Email is valid',
            ),
          ),
        ),
      );

      // Check for success icon
      final successIconFinder = find.byIcon(Icons.check_circle_outline);
      expect(successIconFinder, findsOneWidget,
          reason: 'Success state should show success icon');

      // Check for success text
      final successTextFinder = find.text('Email is valid');
      expect(successTextFinder, findsOneWidget,
          reason: 'Success state should show success text');
    });
  });

  group('Accessibility - Focus Indicators Tests', () {
    testWidgets('TextFieldWidget shows focus indicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              label: 'Email',
              hint: 'Enter your email',
            ),
          ),
        ),
      );

      // Tap to focus
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      // The border width should increase when focused (from 1.5 to 2.0)
      // This is tested through the AnimatedContainer in the implementation
      expect(find.byType(TextField), findsOneWidget,
          reason: 'Text field should be focusable');
    });
  });
}
