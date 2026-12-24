import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_drop_down.dart';
import '/components/clero_notice.dart';
import '/components/clero_sheet.dart';
import '/custom_code/actions/index.dart';
import '/home/modal_bottom_sheet_add_aircraft_type/modal_bottom_sheet_add_aircraft_type_widget.dart';
import 'package:flutter/material.dart';

/// Asks after an RGC in [month] and [year] was saved whether it also counts as
/// the last landing with the aircraft types of the user.
class RgcAircraftSheet extends StatelessWidget {
  const RgcAircraftSheet({super.key, required this.month, required this.year});

  final String month;
  final String year;

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.airplanemode_active_rounded,
        title: 'Do you want to update your aircraft types?',
        closeText: 'Don’t update',
        hasEqualButtons: true,
        button: CleroButton(
          text: 'Yes, update!',
          onPressed: () => _update(context),
        ),
        children: const [
          CleroNotice(
            text: 'Since you have completed an RGC, you are now considered '
                '"recent" for the next 6 months on your aircraft types.',
          ),
        ],
      );

  Future<void> _update(BuildContext context) async {
    final user = currentUserDocument;
    final hasAircraft = user != null &&
        (user.atA220 || user.atA320 || user.atA330340 || user.aTBeoing);
    if (hasAircraft) {
      await _saveLandings();
      if (context.mounted) {
        Navigator.pop(context);
      }
      return;
    }
    // There is nothing to update until the user has chosen the aircraft.
    Navigator.pop(context);
    await showCleroSheet(
      context,
      const ModalBottomSheetAddAircraftTypeWidget(),
    );
    await _saveLandings();
  }

  Future<void> _saveLandings() async {
    final landings = landingsFromRgc(currentUserDocument, month, year);
    if (landings.isNotEmpty) {
      await currentUserReference!.update(landings);
    }
  }
}

/// The profile fields that make the RGC the last landing with every aircraft
/// type the [user] flies, except where the last landing was after the RGC.
Map<String, dynamic> landingsFromRgc(
  UsersRecord? user,
  String month,
  String year,
) {
  if (user == null) {
    return {};
  }
  bool counts(bool isFlown, String landingMonth, String landingYear) =>
      isFlown &&
      _monthNumber(landingMonth, landingYear) <= _monthNumber(month, year);

  final a220 =
      counts(user.atA220, user.lastLandingMonthA220, user.lastLandingYearA220);
  final a320 =
      counts(user.atA320, user.lastLandingMonthA320, user.lastLandingYearA320);
  final a330340 = counts(user.atA330340, user.lastLandingMonthA330340,
      user.lastLandingYearA330340);
  final boeing = counts(
      user.aTBeoing, user.lastLandingMonthBoeing, user.lastLandingYearBoeing);
  final recencyDate = calculateRecencyDate(month, year);
  return createUsersRecordData(
    lastLandingMonthA220: a220 ? month : null,
    lastLandingYearA220: a220 ? year : null,
    recencyDateA220: a220 ? recencyDate : null,
    lastLandingMonthA320: a320 ? month : null,
    lastLandingYearA320: a320 ? year : null,
    recencyDateA320: a320 ? recencyDate : null,
    lastLandingMonthA330340: a330340 ? month : null,
    lastLandingYearA330340: a330340 ? year : null,
    recencyDateA330340: a330340 ? recencyDate : null,
    lastLandingMonthBoeing: boeing ? month : null,
    lastLandingYearBoeing: boeing ? year : null,
    recencyDateBeoing: boeing ? recencyDate : null,
  );
}

/// Counts the months, to compare them. It is negative if nothing was entered.
int _monthNumber(String month, String year) =>
    (int.tryParse(year) ?? -1) * 12 + cleroMonths.indexOf(month);
