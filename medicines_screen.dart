import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../widgets/retry_state.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  int _retryToken = 0;

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('My medicines')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add medicine'),
      ),
      body: StreamBuilder<List<Medicine>>(
        key: ValueKey(_retryToken),
        stream: service.watchMedicines(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return RetryState(
              message: 'Could not load medicines. Check your connection and Firebase setup.',
              onRetry: () => setState(() => _retryToken++),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final items = snapshot.data ?? [];
          if (items.isEmpty) return const _EmptyState();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final medicine = items[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.medication_outlined)),
                  title: Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${medicine.dose} • ${medicine.frequency} • ${medicine.time}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'delete') {
                        try {
                          await service.deleteMedicine(medicine.id);
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not delete medicine: $error')),
                            );
                          }
                          return;
                        }
                        try {
                          await NotificationService.instance.cancel(medicine.id);
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Medicine deleted, but its reminder could not be cancelled: $error')),
                            );
                          }
                        }
                      } else {
                        _showForm(context, medicine: medicine);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showForm(BuildContext context, {Medicine? medicine}) async {
    final name = TextEditingController(text: medicine?.name ?? '');
    final dose = TextEditingController(text: medicine?.dose ?? '');
    final notes = TextEditingController(text: medicine?.notes ?? '');
    String frequency = medicine?.frequency ?? 'Daily';
    TimeOfDay time = _parseTime(medicine?.time);
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(medicine == null ? 'Add medicine' : 'Edit medicine', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Medicine name'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                  const SizedBox(height: 10),
                  TextFormField(controller: dose, decoration: const InputDecoration(labelText: 'Dose (e.g. 1 tablet)'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: frequency,
                    decoration: const InputDecoration(labelText: 'Frequency'),
                    items: const ['Daily', 'Twice daily', 'Weekly', 'As needed'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setSheetState(() => frequency = v ?? 'Daily'),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder time'),
                    subtitle: Text(time.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: time);
                      if (picked != null) setSheetState(() => time = picked);
                    },
                  ),
                  TextFormField(controller: notes, decoration: const InputDecoration(labelText: 'Notes (optional)')),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final item = Medicine(
                        id: medicine?.id ?? '',
                        name: name.text.trim(),
                        dose: dose.text.trim(),
                        frequency: frequency,
                        time: '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                        notes: notes.text.trim(),
                      );
                      late final String documentId;
                      try {
                        documentId = await FirestoreService().saveMedicine(item);
                      } catch (error) {
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(content: Text('Could not save medicine: $error')),
                          );
                        }
                        return;
                      }
                      try {
                        if (item.frequency == 'Daily') {
                          await NotificationService.instance.scheduleDaily(
                            documentId: documentId,
                            title: 'MediTrack reminder',
                            body: 'Time for ${item.name} (${item.dose}).',
                            hour: time.hour,
                            minute: time.minute,
                          );
                        } else {
                          // Do not leave a stale daily reminder for a medicine
                          // whose frequency is not daily.
                          await NotificationService.instance.cancel(documentId);
                        }
                      } catch (error) {
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Medicine saved, but its reminder could not be updated: $error')),
                          );
                        }
                        return;
                      }
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (item.frequency != 'Daily' && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Automatic reminders are currently available for Daily medicines only.'),
                          ),
                        );
                      }
                    },
                    child: const SizedBox(width: double.infinity, child: Center(child: Text('Save medicine'))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    name.dispose();
    dose.dispose();
    notes.dispose();
  }

  static TimeOfDay _parseTime(String? value) {
    if (value == null || !value.contains(':')) return const TimeOfDay(hour: 9, minute: 0);
    final parts = value.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.medication_outlined, size: 56, color: Color(0xFF167D9A)),
        SizedBox(height: 12),
        Text('No medicines yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text('Tap Add medicine to create your first reminder.'),
      ]),
    ),
  );
}

