import 'dart:convert';
import 'package:equatable/equatable.dart';

// Helper function to decode the JSON string
LoginResponse loginResponseFromJson(String str) =>
    LoginResponse.fromJson(json.decode(str));

class LoginResponse extends Equatable {
  final bool success;
  final String message;
  final String? token; // ✅ Make the token nullable (String?)

  const LoginResponse({
    required this.success,
    required this.message,
    this.token, // ✅ Make it an optional parameter
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      // Provide a default value for 'success' in case it's missing
      success: json['success'] ?? false,
      // Provide a default value for 'message'
      message: json['message'] ?? 'An unknown error occurred.',
      // The token will be null if the 'token' key doesn't exist in the JSON
      token: json['token'],
    );
  }

  @override
  List<Object?> get props => [success, message, token];
}
