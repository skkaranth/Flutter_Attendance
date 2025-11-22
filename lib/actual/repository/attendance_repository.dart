import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:fluttertest/actual/models/attendance_logs_response.dart';
import 'package:http/http.dart' as http;
import '../models/attendance_response.dart';
import '../models/login_response.dart';
import '../utils/logger.dart';
import '../utils/storage_utils.dart';

class AttendanceRepository {

  Future<LoginResponse> login(String mobile) async {
    final response = await http.post(
      Uri.parse(
          'https://darkorchid-buffalo-149989.hostingersite.com/poc/validate_user.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile': mobile}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final loginResponse = LoginResponse.fromJson(data);
      if (loginResponse.success) {
        if (loginResponse.token != null) {
          await StorageUtils.saveToken(loginResponse.token!);
        }
      }
      return loginResponse;
    } else {
      throw Exception('Login failed: ${response.statusCode}');
    }
  }

  Future<AttendanceModel> markAttendance({
    required double latitude,
    required double longitude,
    required String token,
    required String punchType,
  }) async {
    talk(
        '*****Attendance mark Repository request:  latitude $latitude, longitude $longitude, token $token, punchType $punchType');
    final response = await http.post(
      Uri.parse(
          'https://darkorchid-buffalo-149989.hostingersite.com/poc/validate_user_location.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'token': token,
        'punch_type': punchType,
      }),
    );

    talk('*****Attendance mark Repository Response from attendance: Status code ${response.statusCode}, body: ${response.body}');
    if (response.statusCode == 200 || response.statusCode == 403) {
      final data = json.decode(response.body);
      final attendanceResponse = AttendanceModel.fromJson(data);

      return attendanceResponse;
    } else {
      throw Exception('Failed to register attendance: ${response.statusCode}');
    }
  }

// Mock attendance list API (you can replace later)
  Future<AttendanceLogs> fetchAttendanceList({required String token}) async {
    final url = Uri.parse(
        'https://darkorchid-buffalo-149989.hostingersite.com/poc/mobile_attendance_logs.php'); // 🔹 Replace
    talk(
        '*****Attendance list request:  latitude $token');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'token': token,
      }),
    );

    talk('*****Attendance list response: Status code ${response.statusCode}');
      talk('*****Attendance list response: body: ${jsonDecode(response.body)}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return AttendanceLogs.fromJson(data);
    } else {
      throw Exception(
          'Failed to fetch attendance list: ${response.statusCode}');
    }
  }
}
