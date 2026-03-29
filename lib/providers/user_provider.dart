import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class UserProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  UserModel? _currentUserProfile;
  bool _isLoading = false;

  UserModel? get currentUserProfile => _currentUserProfile;
  bool get isLoading => _isLoading;

  Future<void> loadUserProfile(String uid) async {
    _isLoading = true;
    notifyListeners();

    _currentUserProfile = await _firebaseService.getUserProfile(uid);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateUsername(String newUsername) async {
    if (_currentUserProfile != null) {
      try {
        _isLoading = true;
        notifyListeners();
        
        await _firebaseService.updateUsername(_currentUserProfile!.uid, newUsername);
        _currentUserProfile = UserModel(
          uid: _currentUserProfile!.uid,
          email: _currentUserProfile!.email,
          username: newUsername,
        );
        
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clearUser() {
    _currentUserProfile = null;
    notifyListeners();
  }
}
