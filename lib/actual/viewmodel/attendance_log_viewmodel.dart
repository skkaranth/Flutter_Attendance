import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/attendance_logs_response.dart';
import '../repository/attendance_repository.dart';
import '../utils/storage_utils.dart';

final attendanceLogProvider =
StateNotifierProvider<AttendanceLogViewModel, AsyncValue<AttendanceLogs?>>(
        (ref) {
      return AttendanceLogViewModel(ref);
    });

class AttendanceLogViewModel extends StateNotifier<AsyncValue<AttendanceLogs>> {
  AttendanceLogViewModel(this._ref) : super(const AsyncValue.loading());

  final Ref _ref;
  final _repo = AttendanceRepository();


  Future<void> fetchAttendanceLogs() async {

    try {
      state = const AsyncValue.loading();
      final token = await StorageUtils.getSavedToken();

      final response = await _repo.fetchAttendanceList(
        token: token ?? ''
      );

      if (response.status == "success") {
        state = AsyncValue.data(response);
      } else {
        state = AsyncValue.error('Failed to attendance list!)', StackTrace.current);
      }
    } on SocketException {
      // ✅ No Internet — just show blank list
      state = AsyncValue.data(
        AttendanceLogs(status: "success",user: User(userId: 0, fullName: ''),  attendanceLogs: []), // assuming `logs` is a list
      );
    } on HttpException {
      // ✅ Server not reachable — keep blank list
      state = AsyncValue.data(
        AttendanceLogs(status: "success",user: User(userId: 0, fullName: ''),  attendanceLogs: []), // assuming `logs` is a list
      );
    } on FormatException {
      // ✅ Invalid JSON — also blank
      state = AsyncValue.data(
        AttendanceLogs(status: "success",user: User(userId: 0, fullName: ''),  attendanceLogs: []), // assuming `logs` is a list
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
