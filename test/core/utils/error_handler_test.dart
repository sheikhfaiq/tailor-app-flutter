import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:mobile/core/utils/error_handler.dart';

void main() {
  group('ErrorHandler Tests', () {
    test(
        'should return connection timeout message for DioExceptionType.connectionTimeout',
        () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: ''),
        type: DioExceptionType.connectionTimeout,
      );
      expect(ErrorHandler.getErrorMessage(dioError),
          contains('Connection timeout'));
    });

    test('should return unique constraint message for database error string',
        () {
      const error = 'Unique constraint failed on the fields: (`phone`)';
      expect(ErrorHandler.getErrorMessage(error),
          contains('Record already exists'));
    });

    test('should return not found message for 404 badResponse', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: ''),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 404,
        ),
      );
      expect(ErrorHandler.getErrorMessage(dioError),
          contains('Resource not found'));
    });

    test('should return bilingual message for unknown error', () {
      expect(ErrorHandler.getErrorMessage('Something went wrong'),
          contains('An unexpected error occurred'));
    });
  });
}
