import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_autocomplete_options_list.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_block_hours_model.dart';
export 'modal_bottom_sheet_add_block_hours_model.dart';

class ModalBottomSheetAddBlockHoursWidget extends StatefulWidget {
  const ModalBottomSheetAddBlockHoursWidget({super.key});

  @override
  State<ModalBottomSheetAddBlockHoursWidget> createState() =>
      _ModalBottomSheetAddBlockHoursWidgetState();
}

class _ModalBottomSheetAddBlockHoursWidgetState
    extends State<ModalBottomSheetAddBlockHoursWidget> {
  late ModalBottomSheetAddBlockHoursModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddBlockHoursModel());

    _model.zrhTextController ??= TextEditingController();
    _model.zrhFocusNode ??= FocusNode();

    _model.hamTextController ??= TextEditingController();
    _model.hamFocusNode ??= FocusNode();

    _model.textFieldHoursTextController ??= TextEditingController();
    _model.textFieldHoursFocusNode ??= FocusNode();

    _model.textFieldMinutesTextController ??= TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.flight_rounded,
        title: 'Add a flight and block hours',
        button: CleroButton(text: 'Save', onPressed: _save),
        children: [
          Row(
            children: [
              Expanded(
                child: CleroTextField(
                  hint: 'ZRH',
                  controller: _model.zrhTextController,
                  focusNode: _model.zrhFocusNode,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  maxLength: 3,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ColorFiltered(
                    colorFilter: cleroVioletInsteadOfBlack,
                    child: Image.asset(
                      'assets/images/FlightTo.png',
                      width: 80.0,
                      height: 24.0,
                    )),
              ),
              Expanded(
                child: CleroTextField(
                  hint: 'HAM',
                  controller: _model.hamTextController,
                  focusNode: _model.hamFocusNode,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  maxLength: 3,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CleroTextField(
                  hint: '07 (hours)',
                  controller: _model.textFieldHoursTextController,
                  focusNode: _model.textFieldHoursFocusNode,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  inputFormatters: [_model.textFieldHoursMask],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(':', style: CleroText.cardTitle),
              ),
              Expanded(child: _minutes()),
            ],
          ),
          Text(
            'Minimum 3 block hours are paid per working day. Adjust your block hours as needed.',
            style: CleroText.help,
          ),
        ],
      );

  Widget _minutes() => Autocomplete<String>(
        initialValue: TextEditingValue(),
        optionsBuilder: (textEditingValue) {
          if (textEditingValue.text == '') {
            return const Iterable<String>.empty();
          }
          return ['00'].where((option) => option
              .toLowerCase()
              .contains(textEditingValue.text.toLowerCase()));
        },
        optionsViewBuilder: (context, onSelected, options) =>
            AutocompleteOptionsList(
          textFieldKey: _model.textFieldMinutesKey,
          textController: _model.textFieldMinutesTextController!,
          options: options.toList(),
          onSelected: onSelected,
          textStyle: CleroText.body,
          textHighlightStyle: TextStyle(),
          elevation: 4.0,
          optionBackgroundColor: CleroColors.surface,
          optionHighlightColor: CleroColors.violetTint,
          maxHeight: 200.0,
        ),
        onSelected: (String selection) {
          safeSetState(() => _model.textFieldMinutesSelectedOption = selection);
          FocusScope.of(context).unfocus();
        },
        fieldViewBuilder:
            (context, textEditingController, focusNode, onEditingComplete) {
          _model.textFieldMinutesFocusNode = focusNode;
          _model.textFieldMinutesTextController = textEditingController;
          return CleroTextField(
            key: _model.textFieldMinutesKey,
            hint: '45 (minutes)',
            controller: textEditingController,
            focusNode: focusNode,
            onEditingComplete: onEditingComplete,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 2,
            inputFormatters: [_model.textFieldMinutesMask],
          );
        },
      );

  Future<void> _save() async {
    _model.durationHours = await actions.autoFillTwoDigits(
      _model.textFieldHoursTextController.text,
    );
    _model.durationMinutes = await actions.autoFillTwoDigits(
      _model.textFieldMinutesTextController.text,
    );
    _model.durationhhmm = await actions.formatDuration(
      _model.durationHours!,
      _model.durationMinutes!,
    );
    await UserFlightsRecord.collection.doc().set(createUserFlightsRecordData(
          flightId: 'X–Y',
          origin: _model.zrhTextController.text,
          destination: _model.hamTextController.text,
          duration: _model.durationhhmm,
          returnFlightId: 'X',
          userId: currentUserUid,
          addedAt: getCurrentTimestamp,
        ));
    Navigator.pop(context);
    safeSetState(() {});
  }
}
