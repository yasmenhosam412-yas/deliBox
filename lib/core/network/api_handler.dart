import 'package:dio/dio.dart';

class ApiExceptionHandler {
  /// True for errors caused by the connection itself (no internet, timeouts),
  /// so screens can show an offline-style error instead of a generic one.
  static bool isNetworkError(dynamic error) {
    if (error is! DioException) return false;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        return false;
    }
  }

  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return 'انتهت مهلة الاتصال، حاول مرة أخرى';

        case DioExceptionType.connectionError:
          return 'لا يوجد اتصال بالإنترنت، تأكد من اتصالك';

        case DioExceptionType.badResponse:
          return _serverMessage(error.response?.data) ??
              _handleStatusCode(error.response);

        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب';

        case DioExceptionType.badCertificate:
          return 'تعذر تأمين الاتصال بالسيرفر';

        case DioExceptionType.unknown:
          return 'حدث خطأ غير متوقع، حاولي مرة أخرى';
      }
    }

    return 'حدث خطأ غير متوقع';
  }

  /// The API message, when the body includes one.
  static String? _serverMessage(dynamic data) {
    if (data is Map) {
      final message = data['message']?.toString().trim() ?? '';
      if (message.isNotEmpty && message.toLowerCase() != 'null') {
        return message;
      }

      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            final text = value.first.toString().trim();
            if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
          } else if (value is String && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
      }
    }

    if (data is String && data.trim().isNotEmpty) return data.trim();
    return null;
  }

  static String _handleStatusCode(Response? response) {
    switch (response?.statusCode) {
      case 400:
        return 'عذراً، البيانات المدخلة غير صحيحة. راجعها وحاول مرة أخرى';

      case 401:
        return 'انتهت صلاحية الجلسة أو بيانات التحقق غير صحيحة';

      case 403:
        return 'عذراً، ليس لديك صلاحية للوصول إلى هذا المحتوى';

      case 404:
        return 'حدث خطأ غير متوقع. لا تقلق، حاول مرة أخرى بعد قليل';

      case 422:
        return 'بعض البيانات غير صحيحة. يرجى مراجعتها';

      case 429:
        return 'لقد حاولت عدة مرات. انتظر قليلاً ثم حاول مرة أخرى';

      case 500:
      case 501:
      case 502:
      case 503:
      case 504:
        return 'نواجه مشكلة بسيطة في السيرفر. حاول مرة أخرى بعد قليل';

      default:
        return 'حدث خطأ غير متوقع. لا تقلق، حاول مرة أخرى بعد قليل';
    }
  }
}
