import 'package:flutter/material.dart';

import '../models/appliance.dart';

class ApplianceCard extends StatelessWidget {
  final Appliance appliance;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onDelete;

  const ApplianceCard({
    super.key,
    required this.appliance,
    required this.onChanged,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF00D6A0);
    const cardColor = Color(0xFF172438);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(appliance.icon, color: green, size: 27),
          title: Text(
            appliance.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('${appliance.watts} W'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: appliance.isOn,
                activeThumbColor: green,
                onChanged: onChanged,
              ),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.white54,
                    size: 22,
                  ),
                  tooltip: 'Remove appliance',
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
