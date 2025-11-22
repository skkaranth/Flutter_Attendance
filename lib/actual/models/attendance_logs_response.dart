class AttendanceLogs {
  final String status;
  final User user;
  final List<AttendanceLog> attendanceLogs;

  AttendanceLogs({
    required this.status,
    required this.user,
    required this.attendanceLogs,
  });

  factory AttendanceLogs.fromJson(Map<String, dynamic> json) {
    return AttendanceLogs(
      status: json['status'] ?? '',
      user: User.fromJson(json['user']),
      attendanceLogs: (json['attendance_logs'] as List)
          .map((e) => AttendanceLog.fromJson(e))
          .toList(),
    );
  }
}

class User {
  final int userId;
  final String fullName;

  User({
    required this.userId,
    required this.fullName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      fullName: json['full_name'],
    );
  }
}

class AttendanceLog {
  final String logDate;
  final String logTime;
  final int branchId;
  final String branchName;
  final String punchType;

  AttendanceLog({
    required this.logDate,
    required this.logTime,
    required this.branchId,
    required this.branchName,
    required this.punchType,
  });

  factory AttendanceLog.fromJson(Map<String, dynamic> json) {
    return AttendanceLog(
      logDate: json['log_date'] ?? '',
      logTime: json['log_time'] ?? '',
      branchId: json['branch_id'] ?? 0,
      branchName: json['branch_name'] ?? '',
      punchType: json['punch_type'] ?? '',
    );
  }
}
