class AttendanceModel {
  final bool success;
  final String message;
  final String userId;
  final String branchId;
  final String distanceM;

  AttendanceModel(
      {required this.success,
      required this.message,
      required this.userId,
      required this.branchId,
      required this.distanceM});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      success: json['success'] ?? '',
      message: json['message'] ?? '',
      userId: json['userId'] ?? '',
      branchId: json['branchId'] ?? '',
      distanceM: json['distanceM'] ?? '',
    );
  }
}
