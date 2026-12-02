import 'package:flutter/material.dart';

class Appliance {
  final String name;
  final int watts;
  final IconData icon;
  bool isOn;

  Appliance({
    required this.name,
    required this.watts,
    required this.icon,
    this.isOn = false,
  });
}
