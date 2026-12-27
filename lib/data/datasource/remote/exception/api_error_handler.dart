import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:syriapharmacy/data/model/error_response.dart';
import 'package:syriapharmacy/features/auth/controllers/auth_controller.dart';
import 'package:syriapharmacy/main.dart';
import 'package:provider/provider.dart';

class ApiErrorHandler {
  /// Pulls a readable message out of a server reply WITHOUT ever throwing.
  /// The reply may be JSON (Map) or something else entirely (an HTML page from
  /// Cloudflare / Laravel maintenance / a 500, a plain String, or null).
  static String? _messageFromData(dynamic data) {
    if (data is! Map) return null;

    final dynamic errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final dynamic first = errors.first;
      if (first is Map && first['message'] != null) {
        return first['message'].toString();
      }
    } else if (errors is Map && errors.isNotEmpty) {
      // Laravel validation style: {"errors": {"email": ["The email is taken"]}}
      final dynamic first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first != null) return first.toString();
    }

    final dynamic message = data['message'];
    return message?.toString();
  }

  static dynamic getMessage(dynamic error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = "Send timeout";
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription =
              "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              final int? statusCode = error.response?.statusCode;
              final dynamic data = error.response?.data;
              switch (statusCode) {
                case 403:
                  errorDescription = _messageFromData(data);
                  if (kDebugMode) {
                    print(
                        "=================403=============>>$errorDescription");
                  }
                  break;
                case 401:
                  errorDescription = _messageFromData(data);
                  final authController =
                  Provider.of<AuthController>(Get.context!, listen: false);
                  // امسح الجلسة بس إذا المستخدم كان مسجّل دخول فعلاً (توكنه انتهى).
                  // الزائر اللي غلط بالإيميل أو كلمة السر ما لازم تنمسح سلته.
                  if (authController.isLoggedIn()) {
                    authController.clearSharedData();
                  }
                  break;
                case 404:
                  break;
                case 400:
                  errorDescription = _messageFromData(data) ?? '';
                  break;
                case 500:
                  if (kDebugMode) {
                    print("-----------500------------->>$data");
                  }
                  errorDescription = 'Internal server error';
                  break;
                case 503:
                  final String? maintenanceMessage = _messageFromData(data);
                  if (maintenanceMessage != null) {
                    errorDescription = maintenanceMessage;
                  }
                  break;
                case 429:
                  errorDescription = error.response?.statusMessage;
                  break;
                default:
                // Always a String (never an ErrorResponse object), so every
                // caller can safely show it.
                  errorDescription = _messageFromData(data) ??
                      "Failed to load data - status code: $statusCode";
              }
              break;
            case DioExceptionType.badCertificate:
            // TODO: Handle this case.
              break;
            case DioExceptionType.connectionError:
            // TODO: Handle this case.
              break;
            case DioExceptionType.unknown:
              errorDescription = "Request to API call limit excited ";
              break;
          }
        } else {
          errorDescription = "Unexpected error occured";
        }
      } catch (e) {
        // Any failure while reading the reply (not only FormatException) must
        // end here, otherwise the caller never gets a result and its button
        // keeps spinning forever.
        if (kDebugMode) {
          print("ApiErrorHandler: could not read the error reply: $e");
        }
        errorDescription = "Unexpected error occured";
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
