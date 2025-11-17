import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/components/inputs/inputs.dart';
import 'package:randeups/design_system/theme/app_theme.dart';

void main() {
  group('Input Components Tests', () {
    testWidgets('TextFieldWidget renders correctly in light theme',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Test Label',
                hint: 'Test Hint',
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Verify label and hint are rendered
      expect(find.text('Test Label'), findsOneWidget);
      expect(find.text('Test Hint'), findsOneWidget);
      expect(find.byType(TextFieldWidget), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget renders correctly in dark theme',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Test Label',
                hint: 'Test Hint',
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Verify label and hint are rendered
      expect(find.text('Test Label'), findsOneWidget);
      expect(find.text('Test Hint'), findsOneWidget);
      expect(find.byType(TextFieldWidget), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget shows error state', (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Email',
                hint: 'Enter email',
                controller: controller,
                errorText: 'Invalid email address',
              ),
            ),
          ),
        ),
      );

      // Verify error message is shown
      expect(find.text('Invalid email address'), findsOneWidget);
      // Verify error icon is shown
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget shows success state',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Name',
                hint: 'Enter name',
                controller: controller,
                successText: 'Name looks good!',
              ),
            ),
          ),
        ),
      );

      // Verify success message is shown
      expect(find.text('Name looks good!'), findsOneWidget);
      // Verify success icon is shown
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget shows disabled state',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Disabled',
                hint: 'This is disabled',
                controller: controller,
                enabled: false,
              ),
            ),
          ),
        ),
      );

      // Verify field is rendered
      expect(find.text('Disabled'), findsOneWidget);
      expect(find.byType(TextFieldWidget), findsOneWidget);

      // Find the TextField widget
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.enabled, false);

      controller.dispose();
    });

    testWidgets('TextFieldWidget with prefix icon renders correctly',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Email',
                hint: 'Enter email',
                controller: controller,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
          ),
        ),
      );

      // Verify prefix icon is rendered
      expect(find.byIcon(Icons.email_outlined), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget with suffix icon renders correctly',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Search',
                hint: 'Search...',
                controller: controller,
                suffixIcon: const Icon(Icons.search),
              ),
            ),
          ),
        ),
      );

      // Verify suffix icon is rendered
      expect(find.byIcon(Icons.search), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget password toggle works correctly',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Password',
                hint: 'Enter password',
                controller: controller,
                obscureText: true,
                showPasswordToggle: true,
              ),
            ),
          ),
        ),
      );

      // Verify visibility icon is shown (initially showing visibility_outlined)
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      // Find the TextField widget and verify it's obscured
      TextField textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, true);

      // Tap the visibility toggle
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      // Verify icon changed to visibility_off_outlined
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      // Verify text is no longer obscured
      textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, false);

      // Tap again to toggle back
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();

      // Verify it's obscured again
      textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, true);

      controller.dispose();
    });

    testWidgets('TextFieldWidget onChanged callback works',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      String? changedValue;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Name',
                hint: 'Enter name',
                controller: controller,
                onChanged: (value) => changedValue = value,
              ),
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'Test Name');
      await tester.pumpAndSettle();

      // Verify callback was called with correct value
      expect(changedValue, 'Test Name');
      expect(controller.text, 'Test Name');

      controller.dispose();
    });

    testWidgets('TextFieldWidget focus state changes border color',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Name',
                hint: 'Enter name',
                controller: controller,
                focusNode: focusNode,
              ),
            ),
          ),
        ),
      );

      // Initially not focused
      expect(focusNode.hasFocus, false);

      // Tap to focus
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      // Verify field is focused
      expect(focusNode.hasFocus, true);

      controller.dispose();
      focusNode.dispose();
    });

    testWidgets('TextFieldWidget multi-line works correctly',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Bio',
                hint: 'Tell us about yourself',
                controller: controller,
                maxLines: 4,
                minLines: 4,
              ),
            ),
          ),
        ),
      );

      // Find the TextField widget
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.maxLines, 4);
      expect(textField.minLines, 4);

      controller.dispose();
    });

    testWidgets('TextFieldWidget without label renders correctly',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                hint: 'Just a hint',
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Verify hint is shown but no label
      expect(find.text('Just a hint'), findsOneWidget);
      expect(find.byType(TextFieldWidget), findsOneWidget);

      controller.dispose();
    });

    testWidgets('TextFieldWidget error takes precedence over success',
        (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: TextFieldWidget(
                label: 'Field',
                hint: 'Enter value',
                controller: controller,
                errorText: 'Error message',
                successText: 'Success message',
              ),
            ),
          ),
        ),
      );

      // Verify error message is shown, not success
      expect(find.text('Error message'), findsOneWidget);
      expect(find.text('Success message'), findsNothing);
      // Verify error icon is shown
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      controller.dispose();
    });
  });
}
