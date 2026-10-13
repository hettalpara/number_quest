import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/app/app.dart';
import 'package:number_quest/app/game_services.dart';
import 'package:number_quest/data/data.dart';
import 'package:number_quest/domain/models/difficulty_tier.dart';

void main() {
  group('Number Quest - Phase 1 Foundation & Navigation Tests', () {
    setUp(() {
      GameServices.reset();
      GameServices.progress = InMemoryProgressRepository();
    });

    // Configure standard Android portrait device viewport for widget tests
    Future<void> setupPortraitDevice(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('Home screen renders brand identity and core actions', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);
      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      // Brand Title and Subtitle
      expect(find.text('Number Quest'), findsOneWidget);
      expect(find.text('Original Arithmetic Crossword Puzzle'), findsOneWidget);

      // Starting Coin Balance Pill (100)
      expect(find.text('100'), findsOneWidget);

      // Prominent Play Button
      expect(find.byKey(const Key('home_play_button')), findsOneWidget);

      // Exactly 3 Difficulty Cards exist: Easy, Medium, Hard
      expect(DifficultyTier.values.length, 3);
      for (final tier in DifficultyTier.values) {
        final cardFinder = find.byKey(Key('difficulty_card_${tier.name}'));
        await tester.ensureVisible(cardFinder);
        expect(cardFinder, findsOneWidget);
        expect(find.text(tier.displayName), findsOneWidget);
      }
      expect(find.byKey(const Key('difficulty_card_expert')), findsNothing);
      expect(find.byKey(const Key('difficulty_card_extra')), findsNothing);

      // Progress and Settings entry points
      final progressFinder = find.byKey(const Key('home_progress_button'));
      await tester.ensureVisible(progressFinder);
      expect(progressFinder, findsOneWidget);

      final settingsFinder = find.byKey(const Key('home_settings_button'));
      await tester.ensureVisible(settingsFinder);
      expect(settingsFinder, findsOneWidget);
    });

    testWidgets(
      'Each difficulty card navigates to Level Selection and returns',
      (WidgetTester tester) async {
        await setupPortraitDevice(tester);
        await tester.pumpWidget(const NumberQuestApp());
        await tester.pumpAndSettle();

        for (final tier in DifficultyTier.values) {
          final cardFinder = find.byKey(Key('difficulty_card_${tier.name}'));
          await tester.ensureVisible(cardFinder);
          await tester.tap(cardFinder);
          await tester.pumpAndSettle();

          // Level Selection screen should show the tier name in the AppBar
          expect(find.text('${tier.displayName} Levels'), findsOneWidget);
          expect(find.text('Progressive Level Unlocks'), findsOneWidget);

          // Tap back button
          await tester.tap(
            find.byKey(const Key('level_selection_back_button')),
          );
          await tester.pumpAndSettle();

          // Should be back on Home
          expect(find.text('Number Quest'), findsOneWidget);
        }
      },
    );

    testWidgets('Progress screen navigates and returns cleanly', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);
      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      final progressFinder = find.byKey(const Key('home_progress_button'));
      await tester.ensureVisible(progressFinder);
      await tester.tap(progressFinder);
      await tester.pumpAndSettle();

      expect(find.text('Player Progress'), findsOneWidget);
      expect(find.text('Player Achievements & Progression'), findsOneWidget);

      // Back navigation
      await tester.tap(find.byKey(const Key('progress_back_button')));
      await tester.pumpAndSettle();

      expect(find.text('Number Quest'), findsOneWidget);
    });

    testWidgets('Settings screen navigates, toggles preferences, and returns', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);
      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      final settingsFinder = find.byKey(const Key('home_settings_button'));
      await tester.ensureVisible(settingsFinder);
      await tester.tap(settingsFinder);
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Gameplay Experience'), findsOneWidget);

      // Toggle sound
      await tester.tap(find.byKey(const Key('settings_sound_switch')));
      await tester.pumpAndSettle();

      // Back navigation
      await tester.tap(find.byKey(const Key('settings_back_button')));
      await tester.pumpAndSettle();

      expect(find.text('Number Quest'), findsOneWidget);
    });

    testWidgets('Level 1 launches Puzzle Screen; Level 2 remains locked', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);
      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      // Navigate to Easy
      await tester.tap(find.byKey(const Key('difficulty_card_easy')));
      await tester.pumpAndSettle();

      // Tap locked Level 2
      await tester.tap(find.byKey(const Key('level_tile_2')));
      await tester.pumpAndSettle();

      // Locked snackbar message displayed
      expect(find.textContaining('Level 2 is locked'), findsOneWidget);
      // Still on Level Selection map
      expect(find.text('Progressive Level Unlocks'), findsOneWidget);

      // Tap unlocked Level 1
      await tester.tap(find.byKey(const Key('level_tile_1')));
      await tester.pumpAndSettle();

      // Puzzle Screen open
      expect(find.text('Easy • Level 1'), findsOneWidget);
      expect(find.text('Playable Arithmetic Crossword'), findsOneWidget);
      expect(find.byKey(const Key('puzzle_undo_button')), findsOneWidget);
      expect(find.byKey(const Key('puzzle_hint_button')), findsOneWidget);

      // Back returns to Level Selection
      await tester.tap(find.byKey(const Key('puzzle_back_button')));
      await tester.pumpAndSettle();
      expect(find.text('Easy Levels'), findsOneWidget);
    });

    testWidgets(
      'Completing puzzle navigates to Victory screen and returns Home',
      (WidgetTester tester) async {
        await setupPortraitDevice(tester);
        await tester.pumpWidget(const NumberQuestApp());
        await tester.pumpAndSettle();

        // Navigate to Puzzle
        await tester.tap(find.byKey(const Key('difficulty_card_easy')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('level_tile_1')));
        await tester.pumpAndSettle();

        // Tap blank cell at Pos(1, 2)
        final blankCellFinder = find.byKey(const Key('cell_1_2'));
        await tester.ensureVisible(blankCellFinder);
        await tester.tap(blankCellFinder);
        await tester.pumpAndSettle();

        // Tap solution tray tile (14)
        final trayTile14Finder = find.byKey(const Key('tray_tile_tile_0_14'));
        await tester.ensureVisible(trayTile14Finder);
        await tester.tap(trayTile14Finder);
        await tester.pumpAndSettle();

        // Check Victory screen appears naturally upon solving the equation
        expect(find.text('Level Completed!'), findsOneWidget);
        expect(find.text('LEVEL CLEARED'), findsOneWidget);
        expect(find.text('+25'), findsOneWidget);
        expect(find.text('Coins'), findsOneWidget);

        // Tap Back to Home
        final homeButtonFinder = find.byKey(const Key('victory_home_button'));
        await tester.ensureVisible(homeButtonFinder);
        await tester.tap(homeButtonFinder);
        await tester.pumpAndSettle();

        // Verified returned to Home screen root
        expect(find.text('Number Quest'), findsOneWidget);
      },
    );
  });
}
