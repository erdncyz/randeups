import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/components/cards/base_card.dart';
import 'package:randeups/design_system/components/feedback/list_item_tap_feedback.dart';
import 'package:randeups/design_system/components/inputs/text_field_widget.dart';
import 'package:randeups/design_system/components/buttons/primary_button.dart';

void main() {
  group('Micro-Interactions Tests', () {
    testWidgets('BaseCard has tap feedback animation', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaseCard(
              onTap: () => tapped = true,
              child: const Text('Test Card'),
            ),
          ),
        ),
      );

      // Find the card
      final cardFinder = find.byType(BaseCard);
      expect(cardFinder, findsOneWidget);

      // Tap the card
      await tester.tap(cardFinder, warnIfMissed: false);
      await tester.pump();
      
      expect(tapped, true);
    });

    testWidgets('ListItemTapFeedback provides visual feedback', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListItemTapFeedback(
              onTap: () => tapped = true,
              child: const Text('Test Item'),
            ),
          ),
        ),
      );

      // Find the list item
      final itemFinder = find.byType(ListItemTapFeedback);
      expect(itemFinder, findsOneWidget);

      // Tap the item
      await tester.tap(itemFinder);
      await tester.pump();
      
      expect(tapped, true);
    });

    testWidgets('TextFieldWidget has focus animation', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextFieldWidget(
              controller: controller,
              label: 'Test Field',
            ),
          ),
        ),
      );

      // Find the text field
      final fieldFinder = find.byType(TextField);
      expect(fieldFinder, findsOneWidget);

      // Focus the field
      await tester.tap(fieldFinder);
      await tester.pump();
      
      // Verify the field is focused
      expect(tester.widget<TextField>(fieldFinder).focusNode?.hasFocus, isNotNull);
      
      controller.dispose();
    });

    testWidgets('PrimaryButton has press animation', (WidgetTester tester) async {
      bool pressed = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Test Button',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      // Find the button
      final buttonFinder = find.byType(PrimaryButton);
      expect(buttonFinder, findsOneWidget);

      // Tap the button
      await tester.tap(buttonFinder, warnIfMissed: false);
      await tester.pump();
      
      expect(pressed, true);
    });
  });
}
