import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../services/firestore_service.dart';
import '../widgets/retry_state.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  int _retryToken = 0;

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add appointment'),
      ),
      body: StreamBuilder<List<Appointment>>(
        key: ValueKey(_retryToken),
        stream: service.watchAppointments(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return RetryState(
              message: 'Could not load appointments. Check your connection and Firebase setup.',
              onRetry: () => setState(() => _retryToken++),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No appointments yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final appointment = items[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.medical_services_outlined),
                  ),
                  title: Text(appointment.doctor),
                  subtitle: Text(
                    '${appointment.specialty}\n'
                    '${DateFormat.yMMMd().format(appointment.date)} • '
                    '${appointment.time}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Appointment actions',
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await _showForm(context, appointment: appointment);
                        return;
                      }
                      try {
                        await service.deleteAppointment(appointment.id);
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not delete appointment: $error')),
                          );
                        }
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

  Future<void> _showForm(
    BuildContext context, {
    Appointment? appointment,
  }) async {
    final doctor = TextEditingController(text: appointment?.doctor ?? '');
    final specialty = TextEditingController(text: appointment?.specialty ?? '');
    final time = TextEditingController(text: appointment?.time ?? '10:00 AM');
    final notes = TextEditingController(text: appointment?.notes ?? '');
    final today = DateUtils.dateOnly(DateTime.now());
    final initialDate = appointment?.date.isBefore(today) == true
        ? today
        : appointment?.date ?? DateTime.now().add(const Duration(days: 1));
    var date = initialDate;
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    appointment == null
                        ? 'New appointment'
                        : 'Edit appointment',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: doctor,
                    decoration: const InputDecoration(labelText: 'Doctor name'),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: specialty,
                    decoration: const InputDecoration(labelText: 'Specialty'),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Appointment date'),
                    subtitle: Text(DateFormat.yMMMMd().format(date)),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: today,
                        lastDate: today.add(const Duration(days: 365 * 3)),
                      );
                      if (picked != null) {
                        setSheetState(() => date = picked);
                      }
                    },
                  ),
                  TextFormField(
                    controller: time,
                    decoration: const InputDecoration(labelText: 'Time'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: notes,
                    decoration: const InputDecoration(labelText: 'Notes (optional)'),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () async {
                      if (!key.currentState!.validate()) return;
                      try {
                        await FirestoreService().saveAppointment(
                          Appointment(
                            id: appointment?.id ?? '',
                            doctor: doctor.text.trim(),
                            specialty: specialty.text.trim(),
                            date: date,
                            time: time.text.trim(),
                            notes: notes.text.trim(),
                          ),
                        );
                        if (sheet.mounted) Navigator.pop(sheet);
                      } catch (error) {
                        if (sheet.mounted) {
                          ScaffoldMessenger.of(sheet).showSnackBar(
                            SnackBar(content: Text('Could not save appointment: $error')),
                          );
                        }
                      }
                    },
                    child: SizedBox(
                      width: double.infinity,
                      child: Center(
                        child: Text(appointment == null
                            ? 'Save appointment'
                            : 'Update appointment'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    doctor.dispose();
    specialty.dispose();
    time.dispose();
    notes.dispose();
  }
}
