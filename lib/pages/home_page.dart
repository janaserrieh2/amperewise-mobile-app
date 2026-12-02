import 'dart:async';

import 'package:flutter/material.dart';

import '../models/appliance.dart';
import '../logic/energy_simulator.dart';
import '../widgets/battery_card.dart';
import '../widgets/power_card.dart';
import 'control_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final EnergySimulator simulator = EnergySimulator();

  Timer? batteryTimer;

  final List<Appliance> appliances = [
    Appliance(
      name: 'Refrigerator',
      watts: 180,
      icon: Icons.kitchen,
      isOn: true,
    ),

    Appliance(name: 'Wi-Fi Router', watts: 55, icon: Icons.wifi, isOn: true),

    Appliance(name: 'Laptop', watts: 110, icon: Icons.laptop, isOn: true),

    Appliance(name: 'Smart TV', watts: 135, icon: Icons.tv),

    Appliance(
      name: 'Washing Machine',
      watts: 520,
      icon: Icons.local_laundry_service,
    ),
  ];

  @override
  void initState() {
    super.initState();
    startBatteryTimer();
  }

  void startBatteryTimer() {
    batteryTimer?.cancel();

    batteryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      final int totalPower = simulator.calculateTotalPower(appliances);

      if (totalPower > 0 && simulator.batteryCharge > 0) {
        setState(() {
          simulator.consumeEnergy(totalPower, 1);
        });
      }
    });
  }

  @override
  void dispose() {
    batteryTimer?.cancel();
    super.dispose();
  }

  String runtimeSummary(double backupHours, int totalPower) {
    if (totalPower == 0) {
      return 'Standby mode — zero active load';
    }

    if (simulator.batteryCharge <= 0) {
      return 'Battery empty — recharge required';
    }

    if (backupHours >= 8) {
      return 'Long backup window for extended outages';
    }

    if (backupHours >= 3) {
      return 'Moderate backup runtime available';
    }

    return 'Short backup window — reduce heavy loads';
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF00D6A0);
    const cardColor = Color(0xFF172438);
    const maxInverterWatts = 1600;

    final int totalPower = simulator.calculateTotalPower(appliances);

    final double backupHours = simulator.calculateBackupHours(totalPower);

    final double loadRatio = simulator.inverterLoadRatio(
      totalPower,
      maxWatts: maxInverterWatts,
    );

    final int activeCount = appliances.where((a) => a.isOn).length;

    final bool isOverload = totalPower > maxInverterWatts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AmpereWise ⚡',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF111C2E),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Welcome Home!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Smart home energy & battery backup simulator.',
              style: TextStyle(color: Colors.white60, fontSize: 15),
            ),

            const SizedBox(height: 22),

            // POWER AND BACKUP CARDS
            Row(
              children: [
                Expanded(
                  child: PowerCard(
                    title: 'Current Power',
                    value: '$totalPower W',
                    icon: Icons.bolt,
                    accentColor: isOverload ? const Color(0xFFEF476F) : green,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: PowerCard(
                    title: 'Backup Time',
                    value: '${backupHours.toStringAsFixed(1)} H',
                    icon: Icons.battery_charging_full,
                    accentColor: simulator.batteryStatusColor(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // BATTERY CARD
            BatteryCard(
              charge: simulator.batteryCharge,
              capacity: simulator.batteryCapacity,
              statusLabel: simulator.batteryStatusLabel(),
              statusColor: simulator.batteryStatusColor(),
            ),

            const SizedBox(height: 16),

            // INVERTER LOAD
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      const Text(
                        'Inverter Load',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        '$totalPower / $maxInverterWatts W',
                        style: TextStyle(
                          color: isOverload ? const Color(0xFFEF476F) : green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),

                    child: LinearProgressIndicator(
                      value: loadRatio,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isOverload ? const Color(0xFFEF476F) : green,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '$activeCount of ${appliances.length} appliances active',
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // BACKUP STATUS
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isOverload
                      ? const Color(0xFFEF476F).withValues(alpha: 0.45)
                      : Colors.white12,
                ),
              ),

              child: Row(
                children: [
                  Icon(
                    isOverload ? Icons.warning_amber_rounded : Icons.bolt,
                    color: isOverload ? const Color(0xFFEF476F) : green,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          isOverload
                              ? 'Inverter Overload Alert'
                              : 'Backup Readiness',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          runtimeSummary(backupHours, totalPower),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // MANAGE APPLIANCES BUTTON
            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: () async {
                  batteryTimer?.cancel();

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ControlPage(
                        appliances: appliances,
                        simulator: simulator,
                      ),
                    ),
                  );

                  if (!mounted) return;

                  setState(() {});

                  startBatteryTimer();
                },

                icon: const Icon(Icons.tune),

                label: const Text(
                  'Manage Appliances',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
