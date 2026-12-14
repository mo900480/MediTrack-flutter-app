import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  const Medicine({
    this.id = '',
    required this.name,
    required this.dose,
    required this.frequency,
    required this.time,
    this.notes = '',
    this.active = true,
  });

  final String id;
  final String name;
  final String dose;
  final String frequency;
  final String time;
  final String notes;
  final bool active;

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    String value(String key, String fallback) {
      final field = map[key];
      return field is String ? field : fallback;
    }

    return Medicine(
      id: id,
      name: value('name', ''),
      dose: value('dose', ''),
      frequency: value('frequency', 'Daily'),
      time: value('time', '09:00'),
      notes: value('notes', ''),
      active: map['active'] is bool ? map['active'] as bool : true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'dose': dose,
        'frequency': frequency,
        'time': time,
        'notes': notes,
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
