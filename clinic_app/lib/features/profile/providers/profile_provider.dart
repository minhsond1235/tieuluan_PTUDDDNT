import 'dart:io';
import 'package:flutter/material.dart';
import '../data/profile_repository.dart';
import '../../auth/data/models/user_model.dart';
import '../../../core/storage/local_storage.dart';

enum ProfileStatus { initial, loading, success, error }

class ProfileProvider extends ChangeNotifier {
  final _repository = ProfileRepository();

  ProfileStatus _status = ProfileStatus.initial;
  String? _error;

  ProfileStatus get status => _status;
  String? get error => _error;
  bool get isLoading => _status == ProfileStatus.loading;

  Future<UserModel?> updateProfile({
    required String name,
    required String phone,
    File? avatarFile,
  }) async {
    _status = ProfileStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final user = await _repository.updateProfile(
        name: name,
        phone: phone.isEmpty ? null : phone,
        avatarFile: avatarFile,
      );
      await LocalStorage.saveUser(user.toJson());
      _status = ProfileStatus.success;
      notifyListeners();
      return user;
    } catch (e) {
      _status = ProfileStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _status = ProfileStatus.loading;
    _error = null;
    notifyListeners();

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _status = ProfileStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ProfileStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
