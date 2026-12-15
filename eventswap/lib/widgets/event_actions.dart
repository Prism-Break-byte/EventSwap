import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/event_service.dart';

/// Vpraša za potrditev in izbriše dogodek. Vrne true, če je bil izbrisan.
Future<bool> confirmDeleteEvent(BuildContext context, EventItem e) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Izbrišem dogodek?'),
      content: Text(e.title),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Prekliči')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Izbriši')),
      ],
    ),
  );
  if (ok != true) return false;
  try {
    await EventService().delete(e.id);
    return true;
  } catch (err) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Napaka: $err')),
      );
    }
    return false;
  }
}
