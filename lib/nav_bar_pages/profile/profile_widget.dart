import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_amount_row.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_navigation.dart';
import '/components/clero_expiry_row.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_sheet.dart';
import '/components/clero_switch_row.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_aircraft_type/modal_bottom_sheet_aircraft_type_widget.dart';
import '/salary_calculator/hourly_rates_form.dart';
import '/salary_calculator/payslip_info_sheet.dart';
import '/profile/notification_setting/notification_setting_widget.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'profile_model.dart';
export 'profile_model.dart';

class ProfileWidget extends StatefulWidget {
  const ProfileWidget({super.key});

  static String routeName = 'Profile';
  static String routePath = '/profile';

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget> {
  late ProfileModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ProfileModel());

    _model.atA220Value =
        valueOrDefault<bool>(currentUserDocument?.atA220, false);
    _model.atA320Value =
        valueOrDefault<bool>(currentUserDocument?.atA320, false);
    _model.atA330340Value =
        valueOrDefault<bool>(currentUserDocument?.atA330340, false);
    _model.aTBoeingValue =
        valueOrDefault<bool>(currentUserDocument?.aTBeoing, false);
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<void> _openSheet(Widget sheet) async {
    await showCleroSheet(context, sheet);
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return CleroTabPage(
      scaffoldKey: scaffoldKey,
      tab: CleroTab.profile,
      sections: [
        CleroSection(
          title: 'Aircraft Types',
          action: CleroIconButton(
            icon: Icons.info_outline_rounded,
            label: 'About aircraft types',
            onPressed: () => _openSheet(
              ModalBottomSheetAircraftTypeWidget(
                requestTypeOutput: '',
                selectedDateOutput: '',
                daysRemainingOutput: '',
                submissionOpenOutput: false,
                submissionOpensInOutput: '',
                calculatedDeadlineOutput: '',
                showWarningTextRadioOutput: false,
                showWarningTextDateOutput: false,
              ),
            ),
          ),
          child: AuthUserStreamWidget(builder: (context) => _aircraftTypes()),
        ),
      ],
      sideSections: [
        AuthUserStreamWidget(builder: (context) => _salaryInformation()),
        CleroSection(
          title: 'Account',
          child: CleroCard(
            rows: [
              if (pushNotifications != null && currentUserUid.isNotEmpty)
                NotificationSettingWidget(
                  notifications: pushNotifications!,
                  uid: currentUserUid,
                ),
              _changePassword(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            children: [
              CleroButton(text: 'Log Out', onPressed: _logOut),
              const SizedBox(height: 12.0),
              CleroButton.danger(
                text: 'Delete Account',
                onPressed: () async =>
                    context.openPage(DeleteAccountWidget.routeName),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aircraftTypes() => CleroCard(
        rows: [
          CleroSwitchRow(
            title: 'Airbus 220',
            value: _model.atA220Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA220Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA220: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Airbus 320',
            value: _model.atA320Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA320Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA320: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Airbus 330/340',
            value: _model.atA330340Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA330340Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA330340: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Boeing 777',
            value: _model.aTBoeingValue!,
            onChanged: (isOn) async {
              safeSetState(() => _model.aTBoeingValue = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(aTBeoing: isOn));
            },
          ),
        ],
      );

  Widget _salaryInformation() {
    final salaryRate = currentUserDocument?.hourlyRateSalary ?? '';
    final vacationRate = currentUserDocument?.hourlyRateVacation ?? '';
    final isComplete = salaryRate != '' && vacationRate != '';
    return CleroSection(
      title: 'Salary Information',
      action: isComplete
          ? null
          : CleroIconButton(
              icon: Icons.info_outline_rounded,
              label: 'About salary information',
              onPressed: () => _openSheet(const PayslipInfoSheet()),
            ),
      child: CleroCard(
        rows: [
          if (salaryRate != '')
            CleroAmountRow(
              title: salaryRateName,
              amount: salaryRate,
              unit: 'CHF',
            ),
          if (vacationRate != '')
            CleroAmountRow(
              title: vacationRateName,
              amount: vacationRate,
              unit: 'CHF',
            ),
          if (!isComplete)
            CleroAddRow(
              title: 'Add your hourly rates',
              onTap: () => _openSheet(
                Builder(
                  builder: (context) => CleroSheet(
                    icon: Icons.payments_outlined,
                    title: 'What are your hourly rates?',
                    hasCross: true,
                    children: [
                      HourlyRatesForm(
                        salaryRate: salaryRate,
                        vacationRate: vacationRate,
                        onSaved: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _changePassword() => InkWell(
        onTap: () => context.openPage(ChangePasswordWidget.routeName),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58.0),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Change Password',
                  style: CleroText.bodySemiBold,
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 24.0,
                color: CleroColors.violet,
              ),
            ],
          ),
        ),
      );

  Future<void> _logOut() async {
    GoRouter.of(context).prepareAuthEvent();
    await authManager.signOut();
    GoRouter.of(context).clearRedirectLocation();

    context.goNamedAuth(
      LoginWidget.routeName,
      context.mounted,
      extra: withoutAnimation,
    );
  }
}
