import 'package:dio/dio.dart';
import '../models/task_model.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      'ApiException: $message${statusCode != null ? ' (HTTP $statusCode)' : ''}';
}

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  final Dio _dio;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  /// Fetch the first [limit] todos from the JSONPlaceholder API.
  Future<List<Task>> fetchTodos({int limit = 200}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/todos',
        queryParameters: {'_limit': limit},
      );

      final data = response.data;
      if (data == null) {
        throw const ApiException('Server returned empty data.');
      }

      return data
          .map((item) => Task.fromApiJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.unknown:
          throw const ApiException(
            'No internet connection. Please check your network and try again.',
          );
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw const ApiException(
            'Request timed out. Please try again.',
          );
        case DioExceptionType.badResponse:
          throw ApiException(
            'Server returned an error.',
            statusCode: e.response?.statusCode,
          );
        default:
          throw ApiException('An unexpected error occurred: ${e.message}');
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }
}