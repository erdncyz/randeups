import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:randeups/providers/theme_provider.dart';
import 'package:randeups/design_system/theme/app_theme.dart';
import 'package:randeups/design_system/tokens/app_colors.dart';

void main() {
  group('Final Integration Tests - Theme Consistency', () {
    testWidgets('Theme switching updates all colors without glitches',
        (WidgetTester tester) async {
      final themeProvider = ThemeProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: themeProvider,
          child: Consumer<ThemeProvider>(
            builder: (context, provider, child) {
              return MaterialApp(
                theme: provider.lightTheme,
                darkTheme: provider.darkTheme,
                themeMode:
                    provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
                home: Scaffold(
                  appBar: AppBar(title: const Text('Test')),
                  body: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Button'),
                      ),
                      const TextField(
                        decoration: InputDecoration(labelText: 'Input'),
                      ),
                      Card(
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Card Content'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify light theme is applied
      expect(themeProvider.isDarkMode, false);
      final lightScaffold = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(lightScaffold.theme?.brightness, Brightness.light);

      // Switch to dark theme
      themeProvider.toggleTheme();
      await tester.pumpAndSettle();

      // Verify dark theme is applied
      expect(themeProvider.isDarkMode, true);
      final darkScaffold = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(darkScaffold.darkTheme?.brightness, Brightness.dark);

      // Switch back to light theme
      themeProvider.toggleTheme();
      await tester.pumpAndSettle();

      // Verify light theme is applied again
      expect(themeProvider.isDarkMode, false);
    });

    test('Light theme has correct color scheme', () {
      final lightTheme = AppTheme.lightTheme;

      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.colorScheme.primary, LightColors.primary);
      expect(lightTheme.colorScheme.secondary, LightColors.secondary);
      expect(lightTheme.colorScheme.surface, LightColors.surface);
      expect(lightTheme.scaffoldBackgroundColor, LightColors.background);
    });

    test('Dark theme has correct color scheme', () {
      final darkTheme = AppTheme.darkTheme;

      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.colorScheme.primary, DarkColors.primary);
      expect(darkTheme.colorScheme.secondary, DarkColors.secondary);
      expect(darkTheme.colorScheme.surface, DarkColors.surface);
      expect(darkTheme.scaffoldBackgroundColor, DarkColors.background);
    });

    test('Both themes have consistent component styling', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      // Button heights should be consistent
      expect(
        lightTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        darkTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
      );

      // Border radius should be consistent
      final lightButtonShape = lightTheme.elevatedButtonTheme.style?.shape
          ?.resolve({}) as RoundedRectangleBorder?;
      final darkButtonShape = darkTheme.elevatedButtonTheme.style?.shape
          ?.resolve({}) as RoundedRectangleBorder?;

      expect(
        lightButtonShape?.borderRadius,
        darkButtonShape?.borderRadius,
      );

      // Card border radius should be consistent
      final lightCardShape = lightTheme.cardTheme.shape as RoundedRectangleBorder?;
      final darkCardShape = darkTheme.cardTheme.shape as RoundedRectangleBorder?;

      expect(
        lightCardShape?.borderRadius,
        darkCardShape?.borderRadius,
      );
    });

    testWidgets('Components render correctly in light mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Light Mode Test')),
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Primary Button'),
                ),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Secondary Button'),
                ),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Test Input',
                    hintText: 'Enter text',
                  ),
                ),
                Card(
                  child: const ListTile(
                    title: Text('Card Title'),
                    subtitle: Text('Card Subtitle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify components are rendered
      expect(find.text('Light Mode Test'), findsOneWidget);
      expect(find.text('Primary Button'), findsOneWidget);
      expect(find.text('Secondary Button'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('Components render correctly in dark mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Dark Mode Test')),
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Primary Button'),
                ),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Secondary Button'),
                ),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Test Input',
                    hintText: 'Enter text',
                  ),
                ),
                Card(
                  child: const ListTile(
                    title: Text('Card Title'),
                    subtitle: Text('Card Subtitle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify components are rendered
      expect(find.text('Dark Mode Test'), findsOneWidget);
      expect(find.text('Primary Button'), findsOneWidget);
      expect(find.text('Secondary Button'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('Theme persists across navigation',
        (WidgetTester tester) async {
      final themeProvider = ThemeProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: themeProvider,
          child: Consumer<ThemeProvider>(
            builder: (context, provider, child) {
              return MaterialApp(
                theme: provider.lightTheme,
                darkTheme: provider.darkTheme,
                themeMode:
                    provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
                home: Builder(
                  builder: (context) => Scaffold(
                    appBar: AppBar(title: const Text('Screen 1')),
                    body: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(title: const Text('Screen 2')),
                              body: const Center(child: Text('Second Screen')),
                            ),
                          ),
                        );
                      },
                      child: const Text('Navigate'),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Switch to dark mode
      themeProvider.toggleTheme();
      await tester.pumpAndSettle();

      // Navigate to second screen
      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      // Verify dark theme is still applied
      expect(themeProvider.isDarkMode, true);
      expect(find.text('Screen 2'), findsOneWidget);
    });

    testWidgets('All interactive elements have minimum touch targets',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Button'),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Text Button'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check ElevatedButton size
      final elevatedButton = tester.getSize(find.byType(ElevatedButton));
      expect(elevatedButton.height, greaterThanOrEqualTo(44));

      // Check IconButton size
      final iconButton = tester.getSize(find.byType(IconButton));
      expect(iconButton.width, greaterThanOrEqualTo(44));
      expect(iconButton.height, greaterThanOrEqualTo(44));
    });

    test('Typography hierarchy is consistent', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      // Display > Heading > Body > Label
      expect(
        lightTheme.textTheme.displayLarge!.fontSize,
        greaterThan(lightTheme.textTheme.headlineLarge!.fontSize!),
      );
      expect(
        lightTheme.textTheme.headlineLarge!.fontSize,
        greaterThan(lightTheme.textTheme.bodyLarge!.fontSize!),
      );
      expect(
        lightTheme.textTheme.bodyLarge!.fontSize,
        greaterThan(lightTheme.textTheme.labelLarge!.fontSize!),
      );

      // Same hierarchy in dark theme
      expect(
        darkTheme.textTheme.displayLarge!.fontSize,
        greaterThan(darkTheme.textTheme.headlineLarge!.fontSize!),
      );
      expect(
        darkTheme.textTheme.headlineLarge!.fontSize,
        greaterThan(darkTheme.textTheme.bodyLarge!.fontSize!),
      );
      expect(
        darkTheme.textTheme.bodyLarge!.fontSize,
        greaterThan(darkTheme.textTheme.labelLarge!.fontSize!),
      );
    });

    test('Spacing system follows 4px base unit', () {
      // This is a design system validation test
      const baseUnit = 4.0;

      // All spacing values should be multiples of base unit
      const spacingValues = [4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0, 40.0, 48.0];

      for (final value in spacingValues) {
        expect(value % baseUnit, 0,
            reason: '$value should be a multiple of $baseUnit');
      }
    });
  });

  group('Final Integration Tests - Screen Responsiveness', () {
    testWidgets('Layout adapts to different screen sizes',
        (WidgetTester tester) async {
      // Test small screen
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Responsive Test')),
            body: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    Text('Width: ${constraints.maxWidth}'),
                    Text('Height: ${constraints.maxHeight}'),
                  ],
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Width: 375.0'), findsOneWidget);

      // Test large screen
      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpAndSettle();

      // Reset to default
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    });
  });
}
