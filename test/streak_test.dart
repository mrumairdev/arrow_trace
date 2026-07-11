import 'package:arrow_trace/app/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeStreak', () {
    final today = DateTime(2026, 7, 11);

    test('first ever completion starts a streak of 1', () {
      expect(
        AppState.computeStreak(
          previousStreak: 0,
          lastCompleted: null,
          today: today,
        ),
        1,
      );
    });

    test('consecutive day increments the streak', () {
      expect(
        AppState.computeStreak(
          previousStreak: 4,
          lastCompleted: DateTime(2026, 7, 10),
          today: today,
        ),
        5,
      );
    });

    test('missing a day resets the streak to 1', () {
      expect(
        AppState.computeStreak(
          previousStreak: 9,
          lastCompleted: DateTime(2026, 7, 9),
          today: today,
        ),
        1,
      );
    });

    test('same-day re-completion keeps the streak', () {
      expect(
        AppState.computeStreak(
          previousStreak: 3,
          lastCompleted: today,
          today: today,
        ),
        3,
      );
    });
  });
}
