import 'package:dio/dio.dart';

class ApiService {
  final Dio dio;
  ApiService({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.alquran.cloud/v1/',
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
            ),
          );
}
