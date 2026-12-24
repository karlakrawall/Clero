import 'package:flutter/material.dart';

/// Opens [sheet] from the bottom. It covers [heightFactor] of the screen.
Future<void> showCleroSheet(
  BuildContext context,
  Widget sheet,
  double heightFactor,
) =>
    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: const Color(0x59000000),
      enableDrag: false,
      context: context,
      builder: (context) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Padding(
          padding: MediaQuery.viewInsetsOf(context),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * heightFactor,
            child: sheet,
          ),
        ),
      ),
    );
