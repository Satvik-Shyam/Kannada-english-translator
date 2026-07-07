import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../models/summary_model.dart';
import '../services/api_service.dart';

enum ProcessingStatus { idle, extracting, generating, translating, done, error }

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class SummaryState {
  final SummaryModel? summary;
  final ProcessingStatus status;
  final String? error;
  final BookModel? currentBook;
  final bool showEnglish;
  final Map<String, dynamic>? qualityMetrics;
  final bool rating;

  const SummaryState({
    this.summary,
    this.status = ProcessingStatus.idle,
    this.error,
    this.currentBook,
    this.showEnglish = false,
    this.qualityMetrics,
    this.rating = false,
  });

  SummaryState copyWith({
    SummaryModel? summary,
    ProcessingStatus? status,
    String? error,
    BookModel? currentBook,
    bool? showEnglish,
    Map<String, dynamic>? qualityMetrics,
    bool? rating,
  }) {
    return SummaryState(
      summary: summary ?? this.summary,
      status: status ?? this.status,
      error: error,
      currentBook: currentBook ?? this.currentBook,
      showEnglish: showEnglish ?? this.showEnglish,
      qualityMetrics: qualityMetrics ?? this.qualityMetrics,
      rating: rating ?? this.rating,
    );
  }
}

class SummaryNotifier extends StateNotifier<SummaryState> {
  final Ref _ref;

  SummaryNotifier(this._ref) : super(const SummaryState());

  void setBook(BookModel book) {
    state = state.copyWith(currentBook: book);
  }

  void toggleLanguage() {
    state = state.copyWith(showEnglish: !state.showEnglish);
  }

  Future<void> generateFromTitle(BookModel book) async {
    state = state.copyWith(
      status: ProcessingStatus.generating,
      currentBook: book,
      summary: null,
      error: null,
      qualityMetrics: null,
    );

    try {
      final api = _ref.read(apiServiceProvider);
      final summary = await api.generateFromTitle(
        book.title,
        summaryLength: book.summaryLength,
      );
      state = state.copyWith(summary: summary, status: ProcessingStatus.done);
      _rateSummary(summary.englishSummary, book.summaryLength);
    } catch (e) {
      state = state.copyWith(
        status: ProcessingStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<void> generateFromText(String text, {String summaryLength = 'detailed'}) async {
    state = state.copyWith(
      status: ProcessingStatus.generating,
      summary: null,
      error: null,
      qualityMetrics: null,
    );

    try {
      final api = _ref.read(apiServiceProvider);
      final summary = await api.generateFromText(
        text,
        summaryLength: summaryLength,
      );
      state = state.copyWith(summary: summary, status: ProcessingStatus.done);
      _rateSummary(summary.englishSummary, summaryLength);
    } catch (e) {
      state = state.copyWith(
        status: ProcessingStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<void> _rateSummary(String englishSummary, String length) async {
    state = state.copyWith(rating: true);
    try {
      final api = _ref.read(apiServiceProvider);
      final metrics = await api.rateSummary(englishSummary, summaryLength: length);
      state = state.copyWith(qualityMetrics: metrics, rating: false);
    } catch (_) {
      state = state.copyWith(rating: false);
    }
  }

  void reset() {
    state = SummaryState(currentBook: state.currentBook);
  }
}

final summaryProvider =
    StateNotifierProvider<SummaryNotifier, SummaryState>((ref) {
  return SummaryNotifier(ref);
});
