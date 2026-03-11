import 'package:dio/dio.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    } else if (error is FormatException) {
      return 'Data format error / ڈیٹا فارمیٹ کی غلطی';
    } else if (error is TypeError) {
      return 'System type error / سسٹم ٹائپ کی غلطی';
    } else {
      final errorStr = error.toString().toLowerCase();

      // Check for common database/server error patterns in the string
      if (errorStr.contains('unique constraint') ||
          errorStr.contains('already exists')) {
        return 'Record already exists / ریکارڈ پہلے سے موجود ہے';
      } else if (errorStr.contains('foreign key constraint') ||
          errorStr.contains('linked')) {
        return 'Cannot delete: record is linked to other data / حذف نہیں کیا جا سکتا: ریکارڈ دوسرے ڈیٹا سے منسلک ہے';
      } else if (errorStr.contains('not found')) {
        return 'Record not found / ریکارڈ نہیں ملا';
      }

      return 'An unexpected error occurred / ایک غیر متوقع غلطی ہوئی: ${error.toString()}';
    }
  }

  static String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout / کنکشن کا وقت ختم ہو گیا';
      case DioExceptionType.sendTimeout:
        return 'Send timeout / بھیجنے کا وقت ختم ہو گیا';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout / وصول کرنے کا وقت ختم ہو گیا';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message']?.toString() ?? '';

        if (statusCode == 401) {
          return 'Unauthorized: Please login again / غیر مجاز: براہ کرم دوبارہ لاگ ان کریں';
        } else if (statusCode == 403) {
          return 'Access denied / رسائی مسترد کر دی گئی';
        } else if (statusCode == 404) {
          return 'Resource not found / ذریعہ نہیں ملا';
        } else if (statusCode == 500) {
          if (message.toLowerCase().contains('database') ||
              message.toLowerCase().contains('prisma')) {
            return 'Database error occurred / ڈیٹا بیس میں خرابی پیش آگئی';
          }
          return 'Server error / سرور کی غلطی';
        }

        if (message.isNotEmpty) {
          // If backend already sends a bilingual message or clear text, use it
          // Otherwise map it if it contains known patterns
          if (message.toLowerCase().contains('already exists')) {
            return 'Record already exists / ریکارڈ پہلے سے موجود ہے';
          }
          return '$message / سسٹم کی خرابی';
        }
        return 'System error ($statusCode) / سسٹم کی خرابی';

      case DioExceptionType.cancel:
        return 'Request cancelled / درخواست منسوخ کر دی گئی';
      case DioExceptionType.connectionError:
        return 'No internet connection / انٹرنیٹ کنکشن نہیں ہے';
      default:
        return 'Network error / نیٹ ورک کی غلطی';
    }
  }
}
