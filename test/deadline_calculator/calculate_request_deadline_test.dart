import 'package:clero/custom_code/actions/calculate_request_deadline.dart';
import 'package:flutter_test/flutter_test.dart';

enum RequestType { flight, shortTermFreeday, longTermFreeday }

/// Returns [deadline, countdown, submission open, submission opens in].
List<String> calculate(String date, RequestType type, DateTime now) =>
    calculateRequestDeadline(
      date,
      type == RequestType.flight,
      type == RequestType.shortTermFreeday,
      type == RequestType.longTermFreeday,
      now: now,
    );

void main() {
  group('deadline date', () {
    final now = DateTime(2025, 6, 1, 10);
    String deadline(String date, RequestType type) =>
        calculate(date, type, now).first;

    test('uses the day that belongs to the request type', () {
      expect(deadline('15/3/2026', RequestType.flight), '19.01.2026');
      expect(deadline('15/3/2026', RequestType.shortTermFreeday), '22.01.2026');
      expect(deadline('15/3/2026', RequestType.longTermFreeday), '08.01.2026');
    });

    test('moves one month earlier for start dates before the 11th', () {
      expect(deadline('10/5/2026', RequestType.flight), '19.02.2026');
      expect(deadline('11/5/2026', RequestType.flight), '19.03.2026');
    });

    test('crosses into the previous year', () {
      expect(deadline('10/3/2026', RequestType.flight), '19.12.2025');
      expect(deadline('11/2/2026', RequestType.flight), '19.12.2025');
      expect(deadline('10/1/2026', RequestType.flight), '19.10.2025');
    });

    test('rejects text that is not a date', () {
      expect(deadline('', RequestType.flight), 'Invalid Date');
      expect(deadline('2026-03-15', RequestType.flight), 'Invalid Date');
    });
  });

  group('countdown to 19 January 2026', () {
    List<String> at(DateTime now) =>
        calculate('15/3/2026', RequestType.flight, now);

    // The time of day must not change the answer.
    for (final (hour, minute) in [(0, 0), (10, 0), (23, 59)]) {
      test('at $hour:${minute.toString().padLeft(2, '0')}', () {
        DateTime january(int day) => DateTime(2026, 1, day, hour, minute);

        expect(at(january(17))[1], 'in 2 days');
        expect(at(january(18))[1], 'in 1 day');
        expect(at(january(19)).take(2), ['19.01.2026', 'Today']);
        expect(at(january(20)).take(2),
            ['You have missed the deadline...', 'N/A']);
      });
    }

    test('is not shifted by the change to summer time', () {
      // Swiss clocks change on 29 March 2026.
      final result =
          calculate('15/6/2026', RequestType.flight, DateTime(2026, 3, 28));
      expect(result.take(2), ['19.04.2026', 'in 22 days']);
    });
  });

  group('short-term freeday submission, open from 9 to 22 January 2026', () {
    List<String> onJanuary(int day) => calculate(
        '15/3/2026', RequestType.shortTermFreeday, DateTime(2026, 1, day, 10));

    test('counts down to the 9th', () {
      expect(onJanuary(7).skip(2), ['false', 'in 2 days']);
      expect(onJanuary(8).skip(2), ['false', 'in 1 day']);
    });

    test('is open from the 9th until the deadline day', () {
      expect(onJanuary(9).skip(2), ['true', 'N/A']);
      expect(onJanuary(22), ['22.01.2026', 'Today', 'true', 'N/A']);
    });

    test('is closed after the deadline', () {
      expect(onJanuary(23).skip(2), ['false', 'N/A']);
    });
  });
}
