import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:syriapharmacy/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/main.dart';

/// بديل آمن لـ request.send(): ما بيرمي استثناء عند انقطاع النت،
/// بيرجع رد 503 فيه JSON بنفس شكل أخطاء السيرفر.
Future<http.StreamedResponse> safeSend(http.BaseRequest request,
    {bool showSnackBar = true}) async {
  try {
    return await request.send().timeout(const Duration(seconds: 60));
  } catch (e) {
    debugPrint('safeSend error: $e');
    final String message = (Get.context != null
        ? getTranslated('no_internet_connection', Get.context!)
        : null) ??
        'No internet connection';
    if (showSnackBar && Get.context != null) {
      showCustomSnackBarWidget(message, Get.context!,
          snackBarType: SnackBarType.error);
    }
    final String body = jsonEncode({
      'errors': [
        {'code': 'connection', 'message': message}
      ]
    });
    return http.StreamedResponse(Stream.value(utf8.encode(body)), 503,
        reasonPhrase: message);
  }
}