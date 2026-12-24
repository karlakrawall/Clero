// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
import '/components/clero_drop_down.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

/// The month of the RGC with the months before and after it. November and
/// December are never in the same period, because a new RGC starts in December.
String calculateGracePeriod(String lastRGCMonth) {
  final month = cleroMonths.indexOf(lastRGCMonth);
  if (month == -1) {
    return '';
  }
  return [
    if (lastRGCMonth != 'December') cleroMonths[(month - 1) % 12],
    lastRGCMonth,
    if (lastRGCMonth != 'November') cleroMonths[(month + 1) % 12],
  ].join(', ');
}

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
