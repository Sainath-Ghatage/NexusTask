import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get userChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ── Auth ───────────────────────────────────────────────────────────────

  Future<UserModel?> signUpWithEmail(
      String email, String password, String username) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      if (cred.user != null) {
        final newUser =
            UserModel(uid: cred.user!.uid, email: email, username: username);
        await _firestore
            .collection('users')
            .doc(cred.user!.uid)
            .set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      debugPrint('SignUp Error: $e');
      rethrow;
    }
    return null;
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return cred.user;
    } catch (e) {
      debugPrint('SignIn Error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async => _auth.signOut();

  // ── Users ──────────────────────────────────────────────────────────────

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> updateUsername(String uid, String newUsername) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'username': newUsername});
  }

  Future<UserModel?> findUserByEmail(String email) async {
    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      return UserModel.fromMap(query.docs.first.data());
    }
    return null;
  }

  // ── Tasks ──────────────────────────────────────────────────────────────

  Future<void> createTask(TaskModel task) async {
    await _firestore.collection('tasks').add(task.toMap());
  }

  /// Updates status. Sets completedAt when moving to 'completed',
  /// clears it when moving away from completed.
  Future<void> updateTaskStatus(String taskId, String status) async {
    final Map<String, dynamic> update = {'status': status};
    if (status == 'completed') {
      update['completedAt'] = Timestamp.now();
    } else {
      update['completedAt'] = FieldValue.delete();
    }
    await _firestore.collection('tasks').doc(taskId).update(update);
  }

  Future<void> updateAcceptanceStatus(
      String taskId, String acceptanceStatus) async {
    final update = <String, dynamic>{'acceptanceStatus': acceptanceStatus};
    if (acceptanceStatus == 'accepted') {
      update['status'] = 'todo';
    }
    await _firestore.collection('tasks').doc(taskId).update(update);
  }

  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }

  // ── Streams ────────────────────────────────────────────────────────────

  /// My Space: tasks I created with no assignee.
  /// Client-side filters out tasks expired from dashboard (completed > 24h).
  Stream<List<TaskModel>> getMySpaceTasks(String uid) {
    return _firestore
        .collection('tasks')
        .where('creatorID', isEqualTo: uid)
        .where('assigneeID', isNull: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => TaskModel.fromMap(d.data(), d.id))
            .where((t) => !t.isExpiredFromDashboard)
            .toList());
  }

  /// History: My Space tasks that have been completed for 24+ hours.
  Stream<List<TaskModel>> getMySpaceHistory(String uid) {
    return _firestore
        .collection('tasks')
        .where('creatorID', isEqualTo: uid)
        .where('assigneeID', isNull: true)
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((s) => s.docs
            .map((d) => TaskModel.fromMap(d.data(), d.id))
            .where((t) => t.isExpiredFromDashboard)
            .toList());
  }

  /// Team Tasks: tasks assigned to this user by email.
  /// Filters out expired tasks client-side.
  Stream<List<TaskModel>> getTeamTasks(String email) {
    return _firestore
        .collection('tasks')
        .where('assigneeEmail', isEqualTo: email)
        .snapshots()
        .map((s) => s.docs
            .map((d) => TaskModel.fromMap(d.data(), d.id))
            .where((t) => !t.isExpiredFromDashboard)
            .toList());
  }

  /// Team Tasks History: team tasks completed for 24+ hours.
  Stream<List<TaskModel>> getTeamHistory(String email) {
    return _firestore
        .collection('tasks')
        .where('assigneeEmail', isEqualTo: email)
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((s) => s.docs
            .map((d) => TaskModel.fromMap(d.data(), d.id))
            .where((t) => t.isExpiredFromDashboard)
            .toList());
  }
}
