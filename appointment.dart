import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  const Appointment({
    this.id = '',
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    this.notes = '',
  });

  final String id;
  final String doctor;
  final String specialty;
  final DateTime date;
  final String time;
  final String notes;

  factory Appointment.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['date'];
    final date = switch (rawDate) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      String value => DateTime.tryParse(value) ?? DateTime(1970),
      _ => DateTime(1970),
    };
    String value(String key) {
      final field = map[key];
      return field is String ? field : '';
    }

    return Appointment(
      id: id,
      doctor: value('doctor'),
      specialty: value('specialty'),
      date: date,
      time: value('time'),
      notes: value('notes'),
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = true}) => {
        'doctor': doctor,
        'specialty': specialty,
        'date': Timestamp.fromDate(date),
        'time': time,
        'notes': notes,
        'updatedAt': FieldValue.serverTimestamp(),
        if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
      };
}
