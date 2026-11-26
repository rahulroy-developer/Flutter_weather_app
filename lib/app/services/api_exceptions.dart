import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String url;
  final String message;
  final int? statusCode;
  final Response? response;

  ApiException({
    required this.url,
    required this.message,
    this.response,
    this.statusCode,
  });

  @override
  String toString() {
    String result = '';

    // Safely extract the nested error message from WeatherAPI
    final errorData = response?.data?['error'];
    if (errorData != null) {
      if (errorData is Map) {
        // If it's a map, grab the specific 'message' string inside it
        result += errorData['message']?.toString() ?? '';
      } else {
        // If it's just a string, grab it directly
        result += errorData.toString();
      }
    }

    if (result.isEmpty) {
      result += message; // Fallback to standard Dio error if API is totally unreachable
    }

    return result;
  }
}