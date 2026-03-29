import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final NotificationService _notifications = NotificationService();
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> createTask({
    required String title,
    required String description,
    required DateTime deadline,
    required String creatorID,
    required String creatorUsername,
    required String assigneeEmail,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      UserModel? assignee = assigneeEmail.isNotEmpty
          ? await _firebaseService.findUserByEmail(assigneeEmail)
          : null;
      final assigneeID = assignee?.uid;
      final acceptanceStatus =
          assigneeEmail.isNotEmpty ? 'pending' : 'accepted';

      final newTask = TaskModel(
        title: title,
        description: description,
        deadline: Timestamp.fromDate(deadline),
        creatorID: creatorID,
        creatorUsername: creatorUsername,
        assigneeEmail: assigneeEmail,
        assigneeID: assigneeID,
        status: 'todo',
        acceptanceStatus: acceptanceStatus,
      );

      await _firebaseService.createTask(newTask);

      _notifications.scheduleDeadlineAlert(title, deadline);

      if (assigneeEmail.isNotEmpty) {
        await _notifications.notifyTaskAssigned(title, assigneeEmail);
        debugPrint('Task assigned to: $assigneeEmail');
      }
    } catch (e) {
      debugPrint('Error creating task: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<TaskModel>> getMySpaceTasks(String uid) =>
      _firebaseService.getMySpaceTasks(uid);

  Stream<List<TaskModel>> getMySpaceHistory(String uid) =>
      _firebaseService.getMySpaceHistory(uid);

  Stream<List<TaskModel>> getTeamTasks(String email) =>
      _firebaseService.getTeamTasks(email);

  Stream<List<TaskModel>> getTeamHistory(String email) =>
      _firebaseService.getTeamHistory(email);

  Future<void> updateTaskStatus(String taskId, String newStatus) async {
    await _firebaseService.updateTaskStatus(taskId, newStatus);
  }

  Future<void> deleteTask(String taskId) async {
    await _firebaseService.deleteTask(taskId);
  }

  Future<void> acceptTask(String taskId) async {
    await _firebaseService.updateAcceptanceStatus(taskId, 'accepted');
  }

  Future<void> rejectTask(String taskId) async {
    await _firebaseService.updateAcceptanceStatus(taskId, 'rejected');
  }
}
