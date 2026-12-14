import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../widgets/retry_state.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  static const _maximumFileSize = 20 * 1024 * 1024;
  final _service = FirestoreService();
  bool _uploading = false;
  int _retryToken = 0;

  Future<void> _upload() async {
    setState(() => _uploading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        withData: true,
      );
      if (result == null) return;

      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw StateError('The selected file could not be read.');
      }
      if (bytes.length > _maximumFileSize) {
        throw StateError('Choose a file smaller than 20 MB.');
      }

      final records = _service.records;
      final record = records.doc();
      final uid = records.parent!.id;
      final storagePath = 'users/$uid/records/${record.id}';
      final storageReference = FirebaseStorage.instance.ref(storagePath);
      try {
        await storageReference.putData(
          bytes,
          SettableMetadata(
            contentType: 'application/octet-stream',
            customMetadata: {'originalName': file.name},
          ),
        );
        await record.set({
          'name': file.name,
          'storagePath': storagePath,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (error) {
        try {
          await storageReference.delete();
        } catch (cleanupError) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Upload failed ($error); cleanup also failed ($cleanupError).')),
            );
          }
          return;
        }
        rethrow;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record uploaded successfully.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _delete(
    DocumentReference<Map<String, dynamic>> document,
    Map<String, dynamic> data,
  ) async {
    try {
      final storagePath = data['storagePath'];
      final storageReference = storagePath is String && storagePath.isNotEmpty
          ? FirebaseStorage.instance.ref(storagePath)
          : FirebaseStorage.instance.refFromURL(data['url'] as String);
      await storageReference.delete();
      await document.delete();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete record: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Medical records')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _uploading ? null : _upload,
          icon: _uploading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file),
          label: Text(_uploading ? 'Uploading...' : 'Upload file'),
        ),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          key: ValueKey(_retryToken),
          stream: _service.records
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return RetryState(
                message: 'Could not load records. Check your connection and Firebase setup.',
                onRetry: () => setState(() => _retryToken++),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final documents = snapshot.data?.docs ?? [];
            if (documents.isEmpty) {
              return const Center(child: Text('No medical records uploaded yet.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: documents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final document = documents[index];
                final data = document.data();
                final rawName = data['name'];
                final name = rawName is String ? rawName : 'Medical document';
                final stamp = data['createdAt'];
                final date = stamp is Timestamp
                    ? DateFormat.yMMMd().format(stamp.toDate())
                    : 'Recently added';
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.description_outlined),
                    ),
                    title: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(date),
                    trailing: IconButton(
                      tooltip: 'Delete record',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(document.reference, data),
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
}
