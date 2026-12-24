import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_base_salary_model.dart';
export 'modal_bottom_sheet_add_base_salary_model.dart';

class ModalBottomSheetAddBaseSalaryWidget extends StatefulWidget {
  const ModalBottomSheetAddBaseSalaryWidget({super.key});

  @override
  State<ModalBottomSheetAddBaseSalaryWidget> createState() =>
      _ModalBottomSheetAddBaseSalaryWidgetState();
}

class _ModalBottomSheetAddBaseSalaryWidgetState
    extends State<ModalBottomSheetAddBaseSalaryWidget> {
  late ModalBottomSheetAddBaseSalaryModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddBaseSalaryModel());

    _model.blockHoursTextController ??= TextEditingController();
    _model.blockHoursFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.attach_money_rounded,
        title: 'What is your base salary?',
        button: CleroButton(
          text: 'Save',
          onPressed: () async {
            await currentUserReference!.update(createUsersRecordData(
              baseSalary: _model.blockHoursTextController.text,
            ));
            Navigator.pop(context);
          },
        ),
        children: [
          CleroTextField(
            label: 'Base Salary',
            hint: '4021',
            controller: _model.blockHoursTextController,
            focusNode: _model.blockHoursFocusNode,
            autofocus: true,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            maxLength: 4,
          ),
        ],
      );
}
