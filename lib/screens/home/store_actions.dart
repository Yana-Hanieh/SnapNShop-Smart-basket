import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/basket_activity.dart';
import 'package:snapnshop/models/basket_device.dart';

/// Bell button on the store screens: shows the events that need attention.
Future<void> showStoreNotifications(BuildContext context, List<BasketEvent> events) {
  final alerts = events.where((e) => e.kind == ActivityKind.attention).toList();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (alerts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Nothing needs your attention right now.'),
              ),
            for (final e in alerts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.butter,
                  child: Icon(Icons.warning_amber_rounded, color: AppColors.charcoal),
                ),
                title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(e.details),
                trailing: Text(e.timeLabel, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Asks for a new basket's ID and location. Returns null when cancelled.
Future<BasketDevice?> showAddDeviceDialog(BuildContext context, Set<String> usedIds) {
  final id = TextEditingController(text: 'SB-');
  final location = TextEditingController();
  String? error;
  return showDialog<BasketDevice>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Add basket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: id,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: 'Basket ID (e.g. SB-041)', errorText: error),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: location,
              decoration: const InputDecoration(labelText: 'Location (e.g. Entrance A)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final code = id.text.trim().toUpperCase();
              if (!RegExp(r'^SB-\d{3}$').hasMatch(code)) {
                setState(() => error = 'Use the format SB-000');
                return;
              }
              if (usedIds.contains(code)) {
                setState(() => error = '$code is already added');
                return;
              }
              Navigator.pop(
                context,
                BasketDevice(
                  id: code,
                  location: location.text.trim().isEmpty ? 'Not set' : location.text.trim(),
                  status: DeviceStatus.online,
                ),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}

enum DeviceAction { restart, remove }

/// The "..." menu of a basket.
Future<DeviceAction?> showDeviceOptions(BuildContext context, BasketDevice device) {
  return showModalBottomSheet<DeviceAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(device.id, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${device.location} · ${device.status.label}'),
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt_rounded),
            title: const Text('Restart basket'),
            onTap: () => Navigator.pop(context, DeviceAction.restart),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Remove from store'),
            onTap: () => Navigator.pop(context, DeviceAction.remove),
          ),
        ],
      ),
    ),
  );
}
