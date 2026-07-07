class SummaryModel {
  final String englishSummary;
  final String kannadaSummary;
  final String audioUrl;

  SummaryModel({
    required this.englishSummary,
    required this.kannadaSummary,
    required this.audioUrl,
  });

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      englishSummary: json['english_summary'] ?? '',
      kannadaSummary: json['kannada_summary'] ?? '',
      audioUrl: json['audio_url'] ?? '',
    );
  }
}
