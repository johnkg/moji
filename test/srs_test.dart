import 'package:flutter_test/flutter_test.dart';
import 'package:moji/srs/scheduler.dart';

void main() {
  const scheduler = Sm2Scheduler();
  final now = DateTime.utc(2026, 1, 1, 12);

  DateTime dueDate(CardState state) =>
      DateTime.fromMillisecondsSinceEpoch(state.dueMs, isUtc: true);

  test('new card graded good is due at the start of tomorrow', () {
    final state = scheduler.review(null, Grade.good, now);
    expect(state.reps, 1);
    expect(state.intervalDays, 1);
    expect(dueDate(state), DateTime.utc(2026, 1, 2));
  });

  test('a card finished in the evening is due the next morning, not 24 hours later', () {
    final evening = DateTime.utc(2026, 1, 1, 22, 30);
    final state = scheduler.review(null, Grade.good, evening);
    expect(state.isDue(DateTime.utc(2026, 1, 1, 23, 59)), isFalse);
    expect(state.isDue(DateTime.utc(2026, 1, 2, 8)), isTrue);
  });

  test('longer waits are also whole days, counted from the start of the day', () {
    final state = scheduler.review(null, Grade.easy, now); // four days
    expect(dueDate(state), DateTime.utc(2026, 1, 5));
  });

  test('new card graded easy skips ahead four days', () {
    final state = scheduler.review(null, Grade.easy, now);
    expect(state.intervalDays, 4);
    expect(state.ease, greaterThan(Sm2Scheduler.startEase));
  });

  test('good answers grow the interval each time', () {
    CardState? state;
    var last = 0;
    for (var i = 0; i < 5; i++) {
      state = scheduler.review(state, Grade.good, now);
      expect(state.intervalDays, greaterThan(last));
      last = state.intervalDays;
    }
    expect(last, greaterThan(14));
  });

  test('again resets reps, counts a lapse and comes back within minutes', () {
    var state = scheduler.review(null, Grade.good, now);
    state = scheduler.review(state, Grade.good, now);
    state = scheduler.review(state, Grade.again, now);
    expect(state.reps, 0);
    expect(state.lapses, 1);
    expect(state.intervalDays, 0);
    expect(state.isDue(now), isFalse);
    expect(state.isDue(now.add(const Duration(minutes: 2))), isTrue);
  });

  test('ease never drops below the floor', () {
    CardState? state;
    for (var i = 0; i < 20; i++) {
      state = scheduler.review(state, Grade.again, now);
    }
    expect(state!.ease, Sm2Scheduler.minEase);
  });

  test('state survives a JSON round trip', () {
    final state = scheduler.review(null, Grade.hard, now);
    final copy = CardState.fromJson(state.toJson());
    expect(copy.reps, state.reps);
    expect(copy.lapses, state.lapses);
    expect(copy.ease, state.ease);
    expect(copy.intervalDays, state.intervalDays);
    expect(copy.dueMs, state.dueMs);
  });
}
