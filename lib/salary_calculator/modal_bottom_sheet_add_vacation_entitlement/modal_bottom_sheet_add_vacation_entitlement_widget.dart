import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_field.dart';
import '/components/clero_text_link.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/profile/modal_bottom_sheet_get_vacation_entitlement/modal_bottom_sheet_get_vacation_entitlement_widget.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_vacation_entitlement_model.dart';
export 'modal_bottom_sheet_add_vacation_entitlement_model.dart';

class ModalBottomSheetAddVacationEntitlementWidget extends StatefulWidget {
  const ModalBottomSheetAddVacationEntitlementWidget({super.key});

  @override
  State<ModalBottomSheetAddVacationEntitlementWidget> createState() =>
      _ModalBottomSheetAddVacationEntitlementWidgetState();
}

class _ModalBottomSheetAddVacationEntitlementWidgetState
    extends State<ModalBottomSheetAddVacationEntitlementWidget> {
  late ModalBottomSheetAddVacationEntitlementModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(
        context, () => ModalBottomSheetAddVacationEntitlementModel());

    _model.vacationEntitlementTextFieldTextController ??=
        TextEditingController();
    _model.vacationEntitlementTextFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.percent_rounded,
        title: 'What is your vacation entitlement?',
        button: CleroButton(
          text: 'Save',
          onPressed: () async {
            await currentUserReference!.update(createUsersRecordData(
              vacationeEntitlement:
                  _model.vacationEntitlementTextFieldTextController.text,
            ));
            Navigator.pop(context);
          },
        ),
        children: [
          CleroTextField(
            label: 'Vacation Entitlement in %',
            hint: '12.00',
            controller: _model.vacationEntitlementTextFieldTextController,
            focusNode: _model.vacationEntitlementTextFieldFocusNode,
            autofocus: true,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            maxLength: 5,
            inputFormatters: [_model.vacationEntitlementTextFieldMask],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CleroTextLink(
              text: 'Need help? Use the ',
              link: 'calculator',
              textAfter: '.',
              onTap: () async {
                Navigator.pop(context);
                await showCleroSheet(
                  context,
                  ModalBottomSheetGetVacationEntitlementWidget(),
                );
              },
            ),
          ),
        ],
      );
}
