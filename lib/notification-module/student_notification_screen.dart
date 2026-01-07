import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class StudentNotificationScreen extends StatefulWidget {
  final String studentId;

  const StudentNotificationScreen({
    super.key,
    required this.studentId,
  });

  @override
  State<StudentNotificationScreen> createState() => _StudentNotificationScreenState();
}

class _StudentNotificationScreenState extends State<StudentNotificationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkUserAndNotifications();
  }

  // ================= CHECK USER AND SETUP =================
  Future<void> _checkUserAndNotifications() async {
    try {
      print('🔄 Student Notification Screen initialized');
      print('🔄 Student ID: ${widget.studentId}');

      // Check if user exists
      final userDoc = await _firestore.collection('users').doc(widget.studentId).get();

      if (!userDoc.exists) {
        setState(() {
          _errorMessage = 'User not found';
          _isLoading = false;
        });
        return;
      }

      final userData = userDoc.data()!;
      print('🔄 User role: ${userData['role']}');
      print('🔄 User name: ${userData['fullName'] ?? userData['name']}');

      // Test query
      final testQuery = await _firestore
          .collection('notifications')
          .where('user_id', isEqualTo: widget.studentId)
          .limit(1)
          .get();

      print('🔄 Test query returned ${testQuery.docs.length} notifications');

      if (testQuery.docs.isNotEmpty) {
        print('🔄 Sample notification data: ${testQuery.docs.first.data()}');
      }

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      print('🔥 Error in init: $e');
      setState(() {
        _errorMessage = 'Error loading: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // ================= MARK AS READ =================
  Future<void> _markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'read': true,
        'read_at': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Marked as read'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      print('🔥 Error marking as read: $e');
    }
  }

  // ================= MARK ALL AS READ =================
  Future<void> _markAllAsRead() async {
    try {
      final unreadNotifications = await _firestore
          .collection('notifications')
          .where('user_id', isEqualTo: widget.studentId)
          .where('read', isEqualTo: false)
          .get();

      if (unreadNotifications.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No unread notifications'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      final batch = _firestore.batch();
      for (var doc in unreadNotifications.docs) {
        batch.update(doc.reference, {
          'read': true,
          'read_at': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Marked ${unreadNotifications.docs.length} notifications as read'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('🔥 Error marking all as read: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ================= NOTIFICATIONS STREAM =================
  Stream<QuerySnapshot<Map<String, dynamic>>> _notificationsStream() {
    return _firestore
        .collection('notifications')
        .where('user_id', isEqualTo: widget.studentId)
        .orderBy('created_at', descending: true)
        .snapshots(includeMetadataChanges: true);
  }

  // ================= BUILD NOTIFICATION ITEM =================
  Widget _buildNotificationItem(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final notificationId = doc.id;
    final isRead = data['read'] == true;

    // Extract data with fallbacks
    final title = data['title'] ?? 'No Title';
    final message = data['message'] ?? 'No Message';
    final lecturerName = data['lecturerName'] ?? 'Lecturer';

    // Handle timestamp
    DateTime date;
    final timestamp = data['created_at'];

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else if (timestamp is String) {
      date = DateTime.tryParse(timestamp) ?? DateTime.now();
    } else {
      date = DateTime.now();
    }

    final formattedDate = DateFormat('dd MMM yyyy').format(date);
    final formattedTime = DateFormat('HH:mm').format(date);
    final timeAgo = _getTimeAgo(date);

    return Dismissible(
      key: Key(notificationId),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        // You can't delete notifications, only mark as read
        return false;
      },
      child: InkWell(
        onTap: () {
          if (!isRead) {
            _markAsRead(notificationId);
          }
        },
        onLongPress: () {
          _showNotificationDetails(context, data, date);
        },
        child: Card(
          elevation: isRead ? 1 : 2,
          color: isRead ? Colors.white : Colors.blue[50],
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            decoration: BoxDecoration(
              border: isRead
                  ? null
                  : Border.all(color: Colors.blue, width: 1),
            ),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isRead ? Colors.grey[300] : Colors.blue[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isRead ? Icons.notifications_none : Icons.notifications_active,
                  color: isRead ? Colors.grey : Colors.blue,
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (!isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person_outline, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'From: $lecturerName',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Spacer(),
                      Text(
                        timeAgo,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  Text(
                    formattedTime,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= SHOW NOTIFICATION DETAILS =================
  void _showNotificationDetails(BuildContext context, Map<String, dynamic> data, DateTime date) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(data['title'] ?? 'Notification'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                data['message'] ?? 'No message',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              _buildDetailRow(Icons.person, 'From:', data['lecturerName'] ?? 'Lecturer'),
              _buildDetailRow(Icons.person, 'To:', data['studentName'] ?? 'Student'),
              _buildDetailRow(Icons.calendar_today, 'Date:', DateFormat('dd MMMM yyyy').format(date)),
              _buildDetailRow(Icons.access_time, 'Time:', DateFormat('HH:mm:ss').format(date)),
              _buildDetailRow(Icons.flag, 'Status:', data['read'] == true ? 'Read' : 'Unread'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  // ================= GET TIME AGO =================
  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} years ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} months ago';
    } else if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  // ================= BUILD EMPTY STATE =================
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          const Text(
            'No Notifications Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'You will see notifications here\nwhen your lecturer sends announcements',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _checkUserAndNotifications,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  // ================= BUILD ERROR STATE =================
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red,
          ),
          const SizedBox(height: 20),
          const Text(
            'Unable to Load Notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _errorMessage ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _checkUserAndNotifications,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: _markAllAsRead,
            tooltip: 'Mark all as read',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkUserAndNotifications,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading notifications...'),
          ],
        ),
      )
          : _errorMessage != null
          ? _buildErrorState()
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _notificationsStream(),
        builder: (context, snapshot) {
          // Handle connection state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Handle errors
          if (snapshot.hasError) {
            print('🔥 Stream error: ${snapshot.error}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.warning,
                    size: 48,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Connection Error',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          }

          // Check if we have data
          final notifications = snapshot.data?.docs ?? [];

          // Show empty state
          if (notifications.isEmpty) {
            return _buildEmptyState();
          }

          // Show notifications count
          final unreadCount = notifications.where((doc) => doc.data()['read'] != true).length;

          return Column(
            children: [
              if (unreadCount > 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.blue[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$unreadCount unread notification${unreadCount > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      TextButton(
                        onPressed: _markAllAsRead,
                        child: const Text('MARK ALL AS READ'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await _checkUserAndNotifications();
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      return _buildNotificationItem(notifications[index]);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}