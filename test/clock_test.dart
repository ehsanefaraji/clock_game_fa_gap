import 'dart:math';
import 'package:clock_game_fa/models/player_progress.dart';
import 'package:clock_game_fa/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Persian digits convert correctly', () {
    expect(fa('0123456789'), '۰۱۲۳۴۵۶۷۸۹');
    expect(fa(60), '۶۰');
  });

  test('wrapTime handles negative and overflow', () {
    expect(wrapTime(-5), 715);
    expect(wrapTime(720), 0);
    expect(wrapTime(1440), 0);
  });

  test('words() uses «پانزده دقیقه» / «سی دقیقه» instead of ربع/نیم', () {
    expect(words(180), 'ساعت سه');
    expect(words(195), 'ساعت سه و پانزده دقیقه');
    expect(words(210), 'ساعت سه و سی دقیقه');
    expect(words(225), 'ساعت سه و چهل و پنج دقیقه');
    expect(words(235), 'پنج دقیقه به چهار');
    expect(words(715), 'پنج دقیقه به دوازده');
    // دقیقه‌های غیر مضرب ۵
    expect(words(196), 'ساعت سه و شانزده دقیقه');
    expect(words(1), 'ساعت دوازده و یک دقیقه');
  });

  test('digitalFa and digitalEn format 12-hour clock', () {
    expect(digitalFa(5), '۱۲:۰۵');
    expect(digitalEn(5), '12:05');
    expect(digitalEn(60), '01:00');
    expect(digitalEn(715), '11:55');
  });

  group('ClockBank', () {
    test('analogFive bank has 144 states (12×12, multiples of 5)', () {
      final bank = ClockBank.instance;
      expect(bank.analogFive.length, 144);
      expect(bank.analogFive.every((t) => t % 5 == 0), isTrue);
      expect(bank.analogFive.every((t) => t >= 0 && t < 720), isTrue);
    });

    test('analogExact bank has 720 states (12×60)', () {
      final bank = ClockBank.instance;
      expect(bank.analogExact.length, 720);
    });

    test('digital bank has 720 states (12×60)', () {
      final bank = ClockBank.instance;
      expect(bank.digital.length, 720);
    });

    test('readQuestion produces 4 distinct options including the answer', () {
      final bank = ClockBank.instance;
      final rng = Random(42);
      for (var i = 0; i < 50; i++) {
        final q = bank.readQuestion(ClockKind.analogExact, rng);
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4, reason: 'options must be distinct');
        expect(q.options, contains(q.answer));
        expect(q.answer, inInclusiveRange(0, 719));
      }
    });

    test('analogFive readQuestion only has 5-multiple options', () {
      final bank = ClockBank.instance;
      final rng = Random(7);
      for (var i = 0; i < 50; i++) {
        final q = bank.readQuestion(ClockKind.analogFive, rng);
        expect(q.options.every((t) => t % 5 == 0), isTrue, reason: 'all options should be 5-multiples');
        expect(q.answer % 5, 0);
      }
    });

    test('setQuestion has empty options (only target)', () {
      final bank = ClockBank.instance;
      final q = bank.setQuestion(ClockKind.digital, Random(3));
      expect(q.options, isEmpty);
      expect(q.answer, inInclusiveRange(0, 719));
    });

    test('makeDifferent produces a different question from previous', () {
      final bank = ClockBank.instance;
      final rng = Random(99);
      var prev = -1;
      for (var i = 0; i < 20; i++) {
        final q = bank.makeDifferent(ClockKind.analogExact, Task.read, rng, prev);
        expect(q.answer, isNot(equals(prev)));
        prev = q.answer;
      }
    });
  });

  group('PlayerProgress', () {
    test('default name and numbersPersian', () {
      final p = PlayerProgress.empty();
      expect(p.name, 'دوست کوچولو');
      expect(p.numbersPersian, isTrue);
    });

    test('name and numbersPersian persist through json', () {
      final p = PlayerProgress.empty()
        ..name = 'آرجین'
        ..numbersPersian = false;
      final restored = PlayerProgress.fromJson(p.toJson());
      expect(restored.name, 'آرجین');
      expect(restored.numbersPersian, isFalse);
    });

    test('all levels unlocked', () {
      final p = PlayerProgress.empty();
      expect(p.open(0, 0), isTrue);
      expect(p.open(0, 1), isTrue);
      expect(p.open(1, 0), isTrue);
      expect(p.open(4, 9), isTrue);
    });

    test('coins and owned items persist', () {
      final p = PlayerProgress.empty();
      p.stars['0:0'] = 3;
      p.stars['0:9'] = 3;
      p.coins = 70;
      p.owned.add('hat');
      p.spent = 60;
      final copy = PlayerProgress.fromJson(p.toJson());
      expect(copy.open(0, 1), isTrue);
      expect(copy.balance, 10);
      expect(copy.owned, contains('hat'));
    });

    test('lastWorld restored and clamped', () {
      final p = PlayerProgress.empty()..lastWorld = 3;
      for (var i = 0; i < 9; i++) {
        p.stars['3:$i'] = 1;
      }
      expect(p.completedWorld(3), isFalse);
      expect(p.nextStoryLevel, 9);
      p.stars['3:9'] = 1;
      final restored = PlayerProgress.fromJson(p.toJson());
      expect(restored.lastWorld, 3);
      expect(restored.completedWorld(3), isTrue);
      expect(restored.completedWorld(0), isFalse);
      expect(PlayerProgress.fromJson(p.toJson()..remove('lastWorld')).lastWorld, 0);
    });
  });
}
