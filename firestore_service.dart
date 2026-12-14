import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medicine.dart';
import '../models/appointment.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('You must be signed in.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _medicines =>
      _db.collection('users').doc(_uid).collection('medicines');

  CollectionReference<Map<String, dynamic>> get _appointments =>
      _db.collection('users').doc(_uid).collection('appointments');

  Stream<List<Medicine>> watchMedicines() => _medicines
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Medicine.fromMap(d.id, d.data())).toList());

  Future<String> saveMedicine(Medicine medicine) async {
    if (medicine.id.isEmpty) {
      final reference = _medicines.doc();
      await reference.set(medicine.toMap());
      return reference.id;
    }
    await _medicines
        .doc(medicine.id)
        .set(medicine.toMap(), SetOptions(merge: true));
    return medicine.id;
  }

  Future<void> deleteMedicine(String id) => _medicines.doc(id).delete();

  Stream<List<Appointment>> watchAppointments() => _appointments
      .orderBy('date')
      .snapshots()
      .map((s) => s.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList());

  Future<String> saveAppointment(Appointment appointment) async {
    if (appointment.id.isEmpty) {
      final reference = _appointments.doc();
      await reference.set(appointment.toMap());
      return reference.id;
    }
    await _appointments.doc(appointment.id).set(
          appointment.toMap(includeCreatedAt: false),
          SetOptions(merge: true),
        );
    return appointment.id;
  }

  Future<void> deleteAppointment(String id) => _appointments.doc(id).delete();

  CollectionReference<Map<String, dynamic>> get records =>
      _db.collection('users').doc(_uid).collection('records');
}
