import 'package:clero/custom_code/actions/calculate_grace_period.dart';
import 'package:clero/custom_code/actions/calculate_recency_date.dart';
import 'package:clero/custom_code/actions/calculate_recency_date_r_g_c.dart';
import 'package:clero/flutter_flow/custom_functions.dart';
import 'package:clero/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

String daysFromNow(int days) =>
    DateFormat('dd.MM.yyyy').format(DateTime.now().add(Duration(days: days)));

void main() {
  test('the year list is always last year, this year and next year', () {
    expect(yearOptions(now: DateTime(2026, 12, 31)), ['2025', '2026', '2027']);
    expect(yearOptions(now: DateTime(2027, 1, 1)), ['2026', '2027', '2028']);
  });

  test('a saved year is preselected only while the list offers it', () {
    final now = DateTime(2027, 1, 1);
    expect(initialYear('2026', now: now), '2026');
    expect(initialYear('2025', now: now), '');
    expect(initialYear('', now: now), '');
    expect(initialYear(null, now: now), '');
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
      expect(await calculateRecencyDateRGC('October', '2026'), '30.11.2027');
    });

    test('a November RGC expires in November', () async {
      final expiry = await calculateRecencyDateRGC('November', '2026');
      expect(expiry, '30.11.2027');
      expect(getRecencyFPDeadline(expiry), '03.10.2027');
    });
  });

  test('the grace period is the RGC month and the months around it', () {
    expect(calculateGracePeriod('January'), 'December, January, February');
    expect(calculateGracePeriod('June'), 'May, June, July');
    expect(calculateGracePeriod('July'), 'June, July, August');
    expect(calculateGracePeriod('October'), 'September, October, November');
    expect(calculateGracePeriod('November'), 'October, November');
    expect(calculateGracePeriod('December'), 'December, January');
    expect(calculateGracePeriod(''), '');
  });

  test('the medical status never mentions the RGC', () {
    expect(getMedicalStatusText(daysFromNow(30)), 'Medical Required');
    expect(getMedicalStatusText(daysFromNow(90)), 'Expiring Soon');
    expect(getMedicalStatusText(daysFromNow(400)), 'Up-to-date');
    expect(getRecencyStatusRGC(daysFromNow(30)), 'RGC Required');
  });

  test('the bar turns orange and red on the same days on every card', () {
    for (final (days, onWhite, onViolet) in [
      (30, CleroColors.statusRed, CleroColors.statusRedOnViolet),
      (90, CleroColors.statusOrange, CleroColors.statusOrangeOnViolet),
      (400, CleroColors.statusGreen, CleroColors.statusGreenOnViolet),
    ]) {
      expect(getProgressBarColor(daysFromNow(days)), onWhite);
      expect(getProgressBarColor(daysFromNow(days), onViolet: true), onViolet);
    }
  });
}
