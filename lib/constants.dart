import 'package:flutter/material.dart';

const kPrimary = Color(0xFF7C5CFF);

Color riskColor(String r) =>
    r == 'High' ? Colors.red : (r == 'Medium' ? Colors.orange : Colors.green);
