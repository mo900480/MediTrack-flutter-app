import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../models/appointment.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'medicines_screen.dart';
import 'medicine_search_screen.dart';
import 'appointments_screen.dart';
import 'records_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Welcome';
    return Scaffold(
      appBar: AppBar(
        title: const Text('MediTrack', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              try {
                await AuthService().signOut();
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not sign out: $error')),
                  );
                }
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Text('Hello 👋', style: Theme.of(context).textTheme.titleMedium),
            Text(email, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF167D9A), Color(0xFF43A6B7)]),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Take care of your health', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                        SizedBox(height: 6),
                        Text('Keep your medicines and appointments in one place.', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Icon(Icons.favorite_rounded, color: Colors.white, size: 48),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Today at a glance', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            StreamBuilder<List<Medicine>>(
              stream: firestore.watchMedicines(),
              builder: (context, snapshot) {
                final count = snapshot.data?.where((m) => m.active).length ?? 0;
                return _SummaryTile(icon: Icons.medication_outlined, title: 'Active medicines', value: '$count', color: const Color(0xFF167D9A));
              },
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Appointment>>(
              stream: firestore.watchAppointments(),
              builder: (context, snapshot) {
                final upcoming = snapshot.data?.where((a) => a.date.isAfter(DateTime.now().subtract(const Duration(days: 1)))).length ?? 0;
                return _SummaryTile(icon: Icons.calendar_month_outlined, title: 'Upcoming appointments', value: '$upcoming', color: const Color(0xFF8B6BC8));
              },
            ),
            const SizedBox(height: 22),
            Text('Quick access', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: [
                _ActionCard(icon: Icons.medication_rounded, title: 'My medicines', onTap: () => _go(context, const MedicinesScreen())),
                _ActionCard(icon: Icons.search_rounded, title: 'Find a medicine', onTap: () => _go(context, const MedicineSearchScreen())),
                _ActionCard(icon: Icons.event_available_rounded, title: 'Appointments', onTap: () => _go(context, const AppointmentsScreen())),
                _ActionCard(icon: Icons.folder_open_rounded, title: 'Medical records', onTap: () => _go(context, const RecordsScreen())),
              ],
            ),
            const SizedBox(height: 18),
            Text('Health note', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('MediTrack helps organize your care. Always follow your clinician’s instructions for medical decisions.'),
            const SizedBox(height: 8),
            Text(DateFormat.yMMMMEEEEd().format(DateTime.now()), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.title, required this.value, required this.color});
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(icon, color: color)),
      title: Text(title),
      trailing: Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
    ),
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: const Color(0xFF167D9A)),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}
