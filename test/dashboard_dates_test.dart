import 'package:clero/custom_code/actions/calculate_recency_date.dart';
import 'package:clero/custom_code/actions/calculate_recency_date_r_g_c.dart';
import 'package:clero/flutter_flow/custom_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

String daysFromNow(int days) =>
    DateFormat('dd.MM.yyyy').format(DateTime.now().add(Duration(days: days)));

void main() {
  group('recentYearOptions', () {
    test('offers the new year from 1 January 2027', () {
      expect(recentYearOptions('', now: DateTime(2026, 12, 31)),
          ['2024', '2025', '2026']);
      expect(recentYearOptions('', now: DateTime(2027, 1, 1)),
          ['2025', '2026', '2027']);
    });

    test('keeps an older saved year without duplicating a recent one', () {
      final now = DateTime(2027, 1, 1);
      expect(recentYearOptions('2024', now: now),
          ['2024', '2025', '2026', '2027']);
      expect(recentYearOptions('2026', now: now), ['2025', '2026', '2027']);
      expect(recentYearOptions(null, now: now), ['2025', '2026', '2027']);
    });
  });

  test('a landing in 2027 gives the right expiry', () {
    expect(calculateRecencyDate('January', '2027'), '31.07.2027');
    expect(calculateRecencyDate('December', '2027'), '30.06.2028');
  });

  group('calculateRecencyDateRGC', () {
    test('a December RGC expires in January, not month 13', () async {
      expect(await calculateRecencyDateRGC('December', '2026'), '31.01.2028');
    });

    test('other months expire at the end of the next month a year later',
        () async {
      expect(await calculateRecencyDateRGC('January', '2027'), '29.02.2028');
      expect(await calculateRecencyDateRGC('July', '2026'), '31.08.2027');
      expect(await calculateRecencyDateRGC('November', '2026'), '31.12.2027');
    });
  });

  test('the medical status never mentions the RGC', () {
    expect(getMedicalStatusText(daysFromNow(30)), 'Medical Required');
    expect(getMedicalStatusText(daysFromNow(90)), 'Expiring Soon');
    expect(getMedicalStatusText(daysFromNow(400)), 'Up-to-date');
    expect(getRecencyStatusRGC(daysFromNow(30)), 'RGC Required');
  });
}
