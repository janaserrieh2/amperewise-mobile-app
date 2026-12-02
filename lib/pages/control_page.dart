import 'dart:async';

import 'package:flutter/material.dart';

import '../models/appliance.dart';
import '../logic/energy_simulator.dart';
import '../widgets/appliance_card.dart';
import '../widgets/scenario_card.dart';

class ControlPage extends StatefulWidget {
  final List<Appliance> appliances;
  final EnergySimulator simulator;

  const ControlPage({
    super.key,
    required this.appliances,
    required this.simulator,
  });

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  final Color green = const Color(0xFF00D6A0);
  final Color cardColor = const Color(0xFF172438);

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _wattsController = TextEditingController();

  Timer? batteryTimer;

  @override
  void initState() {
    super.initState();
    startBatteryTimer();
  }

  void startBatteryTimer() {
    batteryTimer?.cancel();

    batteryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      final int totalPower = widget.simulator.calculateTotalPower(
        widget.appliances,
      );

      if (totalPower > 0 && widget.simulator.batteryCharge > 0) {
        setState(() {
          widget.simulator.consumeEnergy(totalPower, 1);
        });
      }
    });
  }

  @override
  void dispose() {
    batteryTimer?.cancel();
    _nameController.dispose();
    _wattsController.dispose();
    super.dispose();
  }

  void showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFEF476F)
            : const Color(0xFF087F70),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // SELECT ENERGY SCENARIO

  void selectScenario(String scenario) {
    setState(() {
      for (var appliance in widget.appliances) {
        if (scenario == 'Eco Night') {
          appliance.isOn =
              appliance.name == 'Refrigerator' ||
              appliance.name == 'Wi-Fi Router';
        } else if (scenario == 'Work Mode') {
          appliance.isOn =
              appliance.name == 'Refrigerator' ||
              appliance.name == 'Wi-Fi Router' ||
              appliance.name == 'Laptop';
        } else if (scenario == 'Outage Survival') {
          appliance.isOn = appliance.name == 'Refrigerator';
        } else {
          appliance.isOn = false;
        }
      }
    });

    showSnack('Applied "$scenario" scenario');
  }

  // ADD CUSTOM APPLIANCE

  void addCustomAppliance() {
    final String name = _nameController.text.trim();

    final int? watts = int.tryParse(_wattsController.text.trim());

    if (name.isEmpty) {
      showSnack('Please enter an appliance name.', isError: true);
      return;
    }

    if (watts == null || watts <= 0 || watts > 5000) {
      showSnack('Enter valid watts between 1 and 5000 W.', isError: true);
      return;
    }

    setState(() {
      widget.appliances.add(
        Appliance(
          name: name,
          watts: watts,
          icon: Icons.electrical_services,
          isOn: true,
        ),
      );

      _nameController.clear();
      _wattsController.clear();
    });

    showSnack('Added "$name" ($watts W)');
  }

  // REMOVE APPLIANCE

  void removeAppliance(int index) {
    final Appliance removed = widget.appliances[index];

    setState(() {
      widget.appliances.removeAt(index);
    });

    showSnack('Removed "${removed.name}"');
  }

  // RESET SETTINGS

  void resetDefaults() {
    setState(() {
      widget.simulator.batteryCapacity = 2400;
      widget.simulator.batteryCharge = 100;

      widget.appliances
        ..clear()
        ..addAll([
          Appliance(
            name: 'Refrigerator',
            watts: 180,
            icon: Icons.kitchen,
            isOn: true,
          ),

          Appliance(
            name: 'Wi-Fi Router',
            watts: 55,
            icon: Icons.wifi,
            isOn: true,
          ),

          Appliance(name: 'Laptop', watts: 110, icon: Icons.laptop, isOn: true),

          Appliance(name: 'Smart TV', watts: 135, icon: Icons.tv),

          Appliance(
            name: 'Washing Machine',
            watts: 520,
            icon: Icons.local_laundry_service,
          ),
        ]);
    });

    showSnack('System reset to default settings');
  }

  // SMART ENERGY TIP

  String smartTip(int totalPower, double backupHours) {
    if (widget.simulator.batteryCharge <= 0) {
      return 'Tip: Your battery is empty. Recharge it before using appliances.';
    }

    if (totalPower > 1600) {
      return 'Tip: Turn off a heavy appliance to stay under 1600 W.';
    }

    if (widget.simulator.batteryCharge < 25) {
      return 'Tip: Battery is low — switch to Outage Survival to stretch runtime.';
    }

    if (backupHours > 0 && backupHours < 3) {
      return 'Tip: Eco Night can extend your backup runtime significantly.';
    }

    return 'Tip: Balanced load — your inverter and battery are in a safe range.';
  }

  @override
  Widget build(BuildContext context) {
    final int totalPower = widget.simulator.calculateTotalPower(
      widget.appliances,
    );

    final double backupHours = widget.simulator.calculateBackupHours(
      totalPower,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Energy Control',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        backgroundColor: const Color(0xFF111C2E),

        actions: [
          TextButton.icon(
            onPressed: resetDefaults,

            icon: const Icon(Icons.refresh, color: Color(0xFF00D6A0), size: 18),

            label: const Text(
              'Reset',
              style: TextStyle(color: Color(0xFF00D6A0)),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Manage Your Energy',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Control your appliances and battery settings.',
              style: TextStyle(color: Colors.white60),
            ),

            const SizedBox(height: 25),

            // CURRENT POWER AND BACKUP TIME
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Current Power',
                          style: TextStyle(color: Colors.white60),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '$totalPower W',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(height: 45, width: 1, color: Colors.white24),

                  const SizedBox(width: 20),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Backup Time',
                          style: TextStyle(color: Colors.white60),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${backupHours.toStringAsFixed(1)} H',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // BATTERY SETTINGS
            const Text(
              'Battery Settings',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Battery Capacity: ${widget.simulator.batteryCapacity.toInt()} Wh',
                    style: const TextStyle(fontSize: 16),
                  ),

                  Slider(
                    value: widget.simulator.batteryCapacity,

                    min: 1200,
                    max: 5000,
                    divisions: 19,

                    activeColor: green,

                    onChanged: (value) {
                      setState(() {
                        widget.simulator.batteryCapacity = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Battery Charge: ${widget.simulator.batteryCharge.toInt()}%',
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 8),

                  LinearProgressIndicator(
                    value: widget.simulator.batteryCharge / 100,

                    minHeight: 10,

                    backgroundColor: Colors.white12,

                    color: widget.simulator.batteryStatusColor(),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(
                      color: widget.simulator.batteryStatusColor().withValues(
                        alpha: 0.14,
                      ),

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(
                        color: widget.simulator.batteryStatusColor().withValues(
                          alpha: 0.4,
                        ),
                      ),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        const Text(
                          'Detected Status',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),

                        Text(
                          widget.simulator.batteryStatusLabel(),
                          style: TextStyle(
                            color: widget.simulator.batteryStatusColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Battery charge decreases automatically while appliances are running.',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ENERGY SCENARIOS
            const Text(
              'Energy Scenarios',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            ScenarioCard(
              title: 'Eco Night',
              description: 'Keep only essential devices running.',
              icon: Icons.nightlight_round,
              onTap: () => selectScenario('Eco Night'),
            ),

            const SizedBox(height: 12),

            ScenarioCard(
              title: 'Work Mode',
              description: 'Run your laptop and essential devices.',
              icon: Icons.work_outline,
              onTap: () => selectScenario('Work Mode'),
            ),

            const SizedBox(height: 12),

            ScenarioCard(
              title: 'Outage Survival',
              description: 'Save energy during a power outage.',
              icon: Icons.battery_saver,
              onTap: () => selectScenario('Outage Survival'),
            ),

            const SizedBox(height: 12),

            ScenarioCard(
              title: 'All Off',
              description: 'Turn off all connected appliances.',
              icon: Icons.power_settings_new,
              onTap: () => selectScenario('All Off'),
            ),

            const SizedBox(height: 25),

            // ADD CUSTOM APPLIANCE
            const Text(
              'Add Custom Appliance',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),

              child: Column(
                children: [
                  TextField(
                    controller: _nameController,

                    decoration: InputDecoration(
                      hintText: 'Appliance name (e.g., Fan, Heater)',
                      filled: true,
                      fillColor: const Color(0xFF0B1220),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _wattsController,

                          keyboardType: TextInputType.number,

                          decoration: InputDecoration(
                            hintText: 'Watts (e.g., 75)',
                            filled: true,
                            fillColor: const Color(0xFF0B1220),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      ElevatedButton.icon(
                        onPressed: addCustomAppliance,

                        icon: const Icon(Icons.add),

                        label: const Text('Add'),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // APPLIANCES
            const Text(
              'Appliances',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            if (widget.appliances.isEmpty)
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: const Text(
                  'No appliances listed. Add one above or tap Reset.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              ...List.generate(widget.appliances.length, (index) {
                final appliance = widget.appliances[index];

                return ApplianceCard(
                  appliance: appliance,

                  onChanged: (value) {
                    setState(() {
                      appliance.isOn = value;
                    });
                  },

                  onDelete: () => removeAppliance(index),
                );
              }),

            const SizedBox(height: 15),

            // INVERTER WARNING
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: totalPower > 1600
                    ? Colors.red.withValues(alpha: 0.15)
                    : green.withValues(alpha: 0.12),

                borderRadius: BorderRadius.circular(16),
              ),

              child: Row(
                children: [
                  Icon(
                    totalPower > 1600
                        ? Icons.warning_amber
                        : Icons.check_circle,
                    color: totalPower > 1600 ? Colors.red : green,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      totalPower > 1600
                          ? 'Warning: Power exceeds the 1600 W inverter limit!'
                          : 'Your system is operating within the inverter limit.',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // SMART TIP
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),

              child: Text(
                smartTip(totalPower, backupHours),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
