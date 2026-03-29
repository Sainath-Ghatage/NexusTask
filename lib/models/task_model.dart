import 'package:cloud_firestore/cloud_firestore.dart';

/// Status lifecycle: 'todo' → 'in_progress' → 'testing' → 'completed'
/// acceptanceStatus (assigned tasks): 'pending' | 'accepted' | 'rejected'
class TaskModel {
  final String? id;
  final String title;
  final String description;
  final Timestamp deadline;
  final String creatorID;
  final String creatorUsername; // display name of creator
  final String assigneeEmail;
  final String? assigneeID;
  final String status;
  final String acceptanceStatus;
  final Timestamp? completedAt; // set when status → 'completed'

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.creatorID,
    this.creatorUsername = '',
    required this.assigneeEmail,
    this.assigneeID,
    required this.status,
    this.acceptanceStatus = 'accepted',
    this.completedAt,
  });

  bool get isAssigned => assigneeEmail.isNotEmpty;
  bool get isPendingAcceptance => isAssigned && acceptanceStatus == 'pending';
  bool get isRejected => acceptanceStatus == 'rejected';

  /// Whether this task should be hidden from the active dashboard.
  /// Completed tasks disappear after 24 hours.
  bool get isExpiredFromDashboard {
    if (status != 'completed' || completedAt == null) return false;
    final age = DateTime.now().difference(completedAt!.toDate());
    return age.inHours >= 24;
  }

  factory TaskModel.fromMap(Map<String, dynamic> data, String documentId) {
    return TaskModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      deadline: data['deadline'] ?? Timestamp.now(),
      creatorID: data['creatorID'] ?? '',
      creatorUsername: data['creatorUsername'] ?? '',
      assigneeEmail: data['assigneeEmail'] ?? '',
      assigneeID: data['assigneeID'],
      status: data['status'] ?? 'todo',
      acceptanceStatus: data['acceptanceStatus'] ?? 'accepted',
      completedAt: data['completedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'deadline': deadline,
      'creatorID': creatorID,
      'creatorUsername': creatorUsername,
      'assigneeEmail': assigneeEmail,
      'assigneeID': assigneeID,
      'status': status,
      'acceptanceStatus': acceptanceStatus,
      if (completedAt != null) 'completedAt': completedAt,
    };
  }
}
