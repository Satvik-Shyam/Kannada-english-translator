class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const String generateFromTitle = '$baseUrl/generate-from-title';
  static const String generateFromText = '$baseUrl/generate';
  static const String rateSummary = '$baseUrl/rate-summary';

  static const Map<String, String> lengthLabels = {
    'short': '3 min',
    'medium': '5 min',
    'long': '10 min',
    'detailed': '15 min',
  };

  static const List<String> lengthKeys = ['short', 'medium', 'long', 'detailed'];

  static const Map<String, int> lengthMinutes = {
    'short': 3,
    'medium': 5,
    'long': 10,
    'detailed': 15,
  };
}
