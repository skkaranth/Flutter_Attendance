import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertest/actual/repository/attendance_repository.dart';
import 'package:fluttertest/actual/utils/storage_utils.dart';
import '../models/login_response.dart';
import '../utils/network_utils.dart';

final loginViewModelProvider = StateNotifierProvider<LoginViewModel, AsyncValue<LoginResponse?>>((ref) {
  return LoginViewModel(ref);
});

class LoginViewModel extends StateNotifier<AsyncValue<LoginResponse?>> {
  final Ref _ref;
  final _repo = AttendanceRepository();

  LoginViewModel(this._ref) : super(const AsyncValue.data(null));

  Future<bool> hasInternet() async {
    final result = await Connectivity().checkConnectivity();
    if (result == ConnectivityResult.none) return false;

    try {
      final lookup = await InternetAddress.lookup('google.com');
      return lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> login(String mobile) async {
    state = const AsyncValue.loading();
    final hasConnection = await NetworkUtils.hasInternet();
    if (!hasConnection) {
      state = AsyncValue.error('No internet connection', StackTrace.current);
      return;
    }

    try {
      final response = await _repo.login(mobile);
      debugPrint('*****Response from login: $response');
      state = AsyncValue.data(response);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await StorageUtils.getSavedToken();
    debugPrint('*****Checking logged in status, isLoggedIn token: $token');
    return token != null && token.isNotEmpty;
  }
}
