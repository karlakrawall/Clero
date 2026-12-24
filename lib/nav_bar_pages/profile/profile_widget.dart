import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_amount_row.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_row.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_sheet.dart';
import '/components/clero_switch_row.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_aircraft_type/modal_bottom_sheet_aircraft_type_widget.dart';
import '/out_of_scope/modal_bottom_sheet_salary/modal_bottom_sheet_salary_widget.dart';
import '/salary_calculator/modal_bottom_sheet_add_base_salary/modal_bottom_sheet_add_base_salary_widget.dart';
import '/salary_calculator/modal_bottom_sheet_add_vacation_entitlement/modal_bottom_sheet_add_vacation_entitlement_widget.dart';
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

  Future<void> _openSheet(Widget sheet, double heightFactor) async {
    await showCleroSheet(context, sheet, heightFactor);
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
              0.45,
            ),
          ),
          child: AuthUserStreamWidget(builder: (context) => _aircraftTypes()),
        ),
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
                    _goWithoutAnimation(DeleteAccountWidget.routeName),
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
    final baseSalary = valueOrDefault(currentUserDocument?.baseSalary, '');
    final vacation =
        valueOrDefault(currentUserDocument?.vacationeEntitlement, '');
    return CleroSection(
      title: 'Salary Information',
      action: baseSalary != ''
          ? null
          : CleroIconButton(
              icon: Icons.info_outline_rounded,
              label: 'About salary information',
              onPressed: () => _openSheet(
                ModalBottomSheetSalaryWidget(
                  requestTypeOutput: '',
                  selectedDateOutput: '',
                  daysRemainingOutput: '',
                  submissionOpenOutput: false,
                  submissionOpensInOutput: '',
                  calculatedDeadlineOutput: '',
                  showWarningTextRadioOutput: false,
                  showWarningTextDateOutput: false,
                ),
                0.45,
              ),
            ),
      child: CleroCard(
        rows: [
          if (vacation != '')
            CleroAmountRow(
              title: 'Vacation Entitlement',
              amount: vacation,
              unit: '%',
            ),
          if (baseSalary != '')
            CleroAmountRow(
              title: 'Base Salary',
              amount: baseSalary,
              unit: 'CHF',
            ),
          if (vacation == '')
            CleroAddRow(
              title: 'Add your vacation entitlement',
              onTap: () => _openSheet(
                  ModalBottomSheetAddVacationEntitlementWidget(), 0.55),
            ),
          if (baseSalary == '')
            CleroAddRow(
              title: 'Add your base salary',
              onTap: () =>
                  _openSheet(ModalBottomSheetAddBaseSalaryWidget(), 0.5),
            ),
        ],
      ),
    );
  }

  Widget _changePassword() => InkWell(
        onTap: () => _goWithoutAnimation(ChangePasswordWidget.routeName),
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

  void _goWithoutAnimation(String routeName) => context.goNamed(
        routeName,
        extra: <String, dynamic>{
          kTransitionInfoKey: TransitionInfo(
            hasTransition: true,
            transitionType: PageTransitionType.fade,
            duration: Duration(milliseconds: 0),
          ),
        },
      );

  Future<void> _logOut() async {
    GoRouter.of(context).prepareAuthEvent();
    await authManager.signOut();
    GoRouter.of(context).clearRedirectLocation();

    context.goNamedAuth(LoginWidget.routeName, context.mounted);
  }
}
