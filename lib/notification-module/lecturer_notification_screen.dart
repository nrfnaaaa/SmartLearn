import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LecturerNotificationScreen extends StatefulWidget {
  final String lecturerId;
  final String lecturerName;

  const LecturerNotificationScreen({
    super.key,
    required this.lecturerId,
    required this.lecturerName,
  });

  @override
  State<LecturerNotificationScreen> createState() =>
      _LecturerNotificationScreenState();
}

class _LecturerNotificationScreenState
    extends State<LecturerNotificationScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _loading = false;

  Future<void> _sendNotification() async {
    if (_titleController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both title and message')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // 1️⃣ Fetch all students under this lecturer
      final studentsQuery = await _firestore
          .collection('students')
          .where('lecturerId', isEqualTo: widget.lecturerId)
          .get();

      if (studentsQuery.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No students assigned to you')),
        );
        setState(() => _loading = false);
        return;
      }

      // 2️⃣ Create a notification for each student
      final batch = _firestore.batch();
      int sentCount = 0;

      for (var studentDoc in studentsQuery.docs) {
        final studentData = studentDoc.data();
        final studentId = studentData['id'] ?? studentDoc.id;
        final studentName = studentData['name'] ?? 'Student';

        final notificationRef =
        _firestore.collection('notifications').doc();

        batch.set(notificationRef, {
          'user_id': studentId,
          'studentName': studentName,
          'lecturerId': widget.lecturerId,
          'lecturerName': widget.lecturerName,
          'title': _titleController.text.trim(),
          'message': _messageController.text.trim(),
          'read': false,
          'created_at': FieldValue.serverTimestamp(),
        });

        sentCount++;
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification sent to $sentCount students!')),
      );

      _titleController.clear();
      _messageController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending notification: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Notification')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            _loading
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sendNotification,
                child: const Text('Send Notification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
