import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertest/actual/utils/location_utils.dart';
import 'package:fluttertest/actual/utils/storage_utils.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Make sure this is imported

import '../models/attendance_response.dart';
import '../repository/attendance_repository.dart';
import '../utils/network_utils.dart';
import 'package:flutter/services.dart';

final attendanceMarkProvider = StateNotifierProvider<AttendanceMarkViewModel,
    AsyncValue<AttendanceModel?>>((ref) {
  return AttendanceMarkViewModel(ref);
});

class SecurityCheck {
  static const _channel = MethodChannel('security_utils');

  static Future<Map<String, dynamic>> runChecks() async {
    final result = await _channel.invokeMethod<Map>('checkSecurity');
    return Map<String, dynamic>.from(result ?? {});
  }
}

class AttendanceMarkViewModel
    extends StateNotifier<AsyncValue<AttendanceModel?>> {
  final Ref _ref;
  // It's better to read the repository from a provider, but this works for now.
  final _repo = AttendanceRepository();

  // Key to save button state in SharedPreferences
  static const String _showOutButtonKey = 'show_out_button';

  bool showInButton = true;
  bool showOutButton = false;

  bool get canPressIn => showInButton;
  bool get canPressOut => !showOutButton; // Corrected this logic

  AttendanceMarkViewModel(this._ref) : super(const AsyncValue.data(null)) {
    // ✅ Load the saved button state when the ViewModel is created
    _loadButtonState();
  }

  /// Loads the visibility state of the OUT button from SharedPreferences.
  Future<void> _loadButtonState() async {
    final prefs = await SharedPreferences.getInstance();
    // Default to 'false' if no value is saved yet
    final shouldShowOut = prefs.getBool(_showOutButtonKey) ?? false;

    // Update the state and notify listeners to rebuild the UI
    state = state; // This is a trick to trigger a UI update if needed
    showOutButton = shouldShowOut;
    showInButton = !shouldShowOut;
  }

  /// Saves the visibility state of the OUT button to SharedPreferences.
  Future<void> _saveButtonState(bool shouldShowOut) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showOutButtonKey, shouldShowOut);
  }

  Future<void> markAttendance(String punchType) async {
    state = const AsyncValue.loading();
    // ✅ Run security checks before marking attendance
    final checks = await SecurityCheck.runChecks();

    if (checks['developerOptions'] == true) {
      state = AsyncValue.data(
        AttendanceModel(
          success: false,
          message: 'Disable Developer Options before marking attendance.',
          userId: '',
          branchId: '',
          distanceM: '',
        ),
      );
      return;
    }

    if (checks['rooted'] == true || checks['emulator'] == true) {
      state = AsyncValue.data(
        AttendanceModel(
          success: false,
          message: 'Attendance not allowed on rooted or emulator devices.',
          userId: '',
          branchId: '',
          distanceM: '',
        ),
      );
      return;
    }

    if (checks['vpn'] == true) {
      state = AsyncValue.data(
        AttendanceModel(
          success: false,
          message: 'VPN detected. Please disable VPN and try again.',
          userId: '',
          branchId: '',
          distanceM: '',
        ),
      );
      return;
    }
    final hasConnection = await NetworkUtils.hasInternet();
    if (!hasConnection) {
      state = AsyncValue.data(
        AttendanceModel(
          success: false,
          message: 'No internet connection',
          userId: '',
          branchId: '',
          distanceM: '',
        ),
      );
      return;
    }
    try {
      final token = await StorageUtils.getSavedToken();
      final position = await LocationUtils.determinePosition();
      if (position.isMocked) {
        state = AsyncValue.data(
          AttendanceModel(
            success: false,
            message: 'Mock location detected. Attendance denied.',
            userId: '',
            branchId: '',
            distanceM: '',
          ),
        );
        return;
      }
      final response = await _repo.markAttendance(
        latitude: position.latitude,
        longitude: position.longitude,
        token: token ?? '',
        punchType: punchType,
      );

      if (response.success) {
        if (punchType == 'in') {
          showOutButton = true;
          showInButton = false;
          // ✅ Save the new state
          await _saveButtonState(true);
        } else if (punchType == 'out') {
          showOutButton = false;
          showInButton = true;
          // ✅ Save the new state
          await _saveButtonState(false);
        }
        // Set state after updating buttons
        state = AsyncValue.data(response);
      } else {
        // failed response from API
        state = AsyncValue.data(response);
      }
    } on SocketException {
      state = AsyncValue.data(
        AttendanceModel(
            success: false,
            message: 'Could not connect to the server.',
            userId: '',
            branchId: '',
            distanceM: ''),
      );
    } on HttpException {
      state = AsyncValue.data(
        AttendanceModel(
            success: false,
            message: 'Server error occurred.',
            userId: '',
            branchId: '',
            distanceM: ''),
      );
    } on FormatException {
      state = AsyncValue.data(
        AttendanceModel(
            success: false,
            message: 'Invalid response from server.',
            userId: '',
            branchId: '',
            distanceM: ''),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
