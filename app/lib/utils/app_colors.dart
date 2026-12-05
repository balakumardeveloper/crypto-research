import 'package:flutter/material.dart';

const Color kGain = Color(0xFF16C784);
const Color kLoss = Color(0xFFEA3943);

/// Green for positive, red for negative, grey when unknown.
Color changeColor(double? change, Color fallback) {
  if (change == null) return fallback;
  return change >= 0 ? kGain : kLoss;
}
