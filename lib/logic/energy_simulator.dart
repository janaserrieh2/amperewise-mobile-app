import 'package:flutter/material.dart';

import '../models/appliance.dart';

class EnergySimulator {
  double batteryCapacity;
  double batteryCharge;

  static const double efficiency = 0.85;

  EnergySimulator({this.batteryCapacity = 2400, this.batteryCharge = 100});

  // Calculate total power consumed by active appliances
  int calculateTotalPower(List<Appliance> appliances) {
    int total = 0;

    for (final appliance in appliances) {
      if (appliance.isOn) {
        total += appliance.watts;
      }
    }

    return total;
  }

  // Calculate remaining backup time
  double calculateBackupHours(int totalWatts) {
    if (totalWatts <= 0) return 0;

    final double availableWh =
        batteryCapacity * (batteryCharge / 100) * efficiency;

    return availableWh / totalWatts;
  }

  // Calculate inverter load percentage
  double inverterLoadRatio(int totalWatts, {int maxWatts = 1600}) {
    if (totalWatts <= 0 || maxWatts <= 0) return 0.0;

    return (totalWatts / maxWatts).clamp(0.0, 1.0).toDouble();
  }

  // Automatically decrease battery charge
  void consumeEnergy(int totalWatts, double seconds) {
    if (totalWatts <= 0 || batteryCharge <= 0) return;

    if (batteryCapacity <= 0) return;

    final double consumedWh = totalWatts * seconds / 3600;

    final double percentageConsumed =
        (consumedWh / (batteryCapacity * efficiency)) * 100;

    batteryCharge = (batteryCharge - percentageConsumed).clamp(0.0, 100.0);
  }

  // Battery status
  String batteryStatusLabel() {
    if (batteryCharge >= 80) return 'Full & Ready';
    if (batteryCharge >= 50) return 'Healthy Reserve';
    if (batteryCharge >= 25) return 'Moderate Charge';

    return 'Critical Battery';
  }

  Color batteryStatusColor() {
    if (batteryCharge >= 50) {
      return const Color(0xFF00D6A0);
    }

    if (batteryCharge >= 25) {
      return const Color(0xFFFFB703);
    }

    return const Color(0xFFEF476F);
  }
}
