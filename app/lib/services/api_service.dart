import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/summary_model.dart';

class ApiService {
  final Dio _dio;

  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 600),
              sendTimeout: const Duration(seconds: 300),
            ));

  Future<SummaryModel> generateFromTitle(
    String title, {
    String summaryLength = 'detailed',
  }) async {
    final response = await _dio.post(
      ApiConstants.generateFromTitle,
      data: {'title': title, 'summary_length': summaryLength},
    );
    return SummaryModel.fromJson(response.data);
  }

  Future<SummaryModel> generateFromText(
    String text, {
    String summaryLength = 'detailed',
  }) async {
    final response = await _dio.post(
      ApiConstants.generateFromText,
      data: {'text': text, 'summary_length': summaryLength},
    );
    return SummaryModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> rateSummary(
    String summary, {
    String summaryLength = 'detailed',
  }) async {
    final response = await _dio.post(
      ApiConstants.rateSummary,
      data: {'summary': summary, 'summary_length': summaryLength},
    );
    return response.data as Map<String, dynamic>;
  }
}
