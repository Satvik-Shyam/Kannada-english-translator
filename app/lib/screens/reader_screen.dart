import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../providers/summary_provider.dart';
import '../models/summary_model.dart';

class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(summaryProvider);

    if (state.status == ProcessingStatus.idle && state.summary == null) {
      return _InputModeSelector();
    }

    if (state.status == ProcessingStatus.generating) {
      return _LoadingState();
    }

    if (state.status == ProcessingStatus.error) {
      return _ErrorState(error: state.error ?? 'Unknown error');
    }

    if (state.summary != null) {
      return _SummaryView(
        summary: state.summary!,
        showEnglish: state.showEnglish,
        bookTitle: state.currentBook?.title ?? 'Text Summary',
        qualityMetrics: state.qualityMetrics,
        isRating: state.rating,
      );
    }

    return _InputModeSelector();
  }
}

// ─── INPUT MODE TOGGLE ──────────────────────────────────────────────

enum _InputMode { book, text }

class _InputModeSelector extends ConsumerStatefulWidget {
  @override
  ConsumerState<_InputModeSelector> createState() => _InputModeSelectorState();
}

class _InputModeSelectorState extends ConsumerState<_InputModeSelector> {
  _InputMode _mode = _InputMode.book;
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reader', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _ModeToggle(mode: _mode, onChanged: (m) => setState(() => _mode = m)),
              const SizedBox(height: 24),
              Expanded(child: _buildInput()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput() {
    final state = ref.watch(summaryProvider);
    final book = state.currentBook;
    final selectedLength = book?.summaryLength ?? 'detailed';

    switch (_mode) {
      case _InputMode.book:
        return _BookInput(selectedLength: selectedLength);
      case _InputMode.text:
        return _TextInput(controller: _textController, selectedLength: selectedLength);
    }
  }

}

class _ModeToggle extends StatelessWidget {
  final _InputMode mode;
  final ValueChanged<_InputMode> onChanged;

  const _ModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(_InputMode.book),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: mode == _InputMode.book ? const Color(0xFF6C63FF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book, size: 18),
                    SizedBox(width: 8),
                    Text('Book Title', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(_InputMode.text),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: mode == _InputMode.text ? const Color(0xFF6C63FF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.text_fields, size: 18),
                    SizedBox(width: 8),
                    Text('Paste Text', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookInput extends ConsumerWidget {
  final String selectedLength;

  const _BookInput({required this.selectedLength});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(summaryProvider);
    final book = state.currentBook;

    if (book == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app, size: 64, color: Colors.grey.shade700),
            const SizedBox(height: 16),
            Text('Tap a book in Discover', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
            const SizedBox(height: 8),
            Text('or switch to Paste Text mode', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          if (book.coverImage.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(book.coverImage, height: 200, width: 140, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
            ),
          const SizedBox(height: 20),
          Text(book.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          if (book.author.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(book.author, style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
          ],
          const SizedBox(height: 32),
          _LengthSelector(selectedLength: selectedLength),
        ],
      ),
    );
  }
}

class _TextInput extends ConsumerWidget {
  final TextEditingController controller;
  final String selectedLength;

  const _TextInput({required this.controller, required this.selectedLength});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2A2A3E)),
            ),
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontSize: 15, height: 1.5),
              decoration: InputDecoration(
                hintText: 'Paste book text here...\n\nSupports large documents up to 90+ pages.',
                hintStyle: TextStyle(color: Colors.grey.shade600),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(20),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _LengthSelector(selectedLength: selectedLength, textController: controller),
        ],
      ),
    );
  }
}

// ─── LENGTH SELECTOR ────────────────────────────────────────────────

class _LengthSelector extends ConsumerWidget {
  final String selectedLength;
  final TextEditingController? textController;

  const _LengthSelector({required this.selectedLength, this.textController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lengths = ApiConstants.lengthKeys;

    return Column(
      children: [
        Text('Summary Length', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: lengths.map((key) {
            final isSelected = selectedLength == key;
            return GestureDetector(
              onTap: () {
                final book = ref.read(summaryProvider).currentBook;
                if (book != null) {
                  ref.read(summaryProvider.notifier).setBook(book.copyWith(summaryLength: key));
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFF2A2A3E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isSelected ? const Color(0xFF6C63FF) : Colors.grey.shade700),
                ),
                child: Column(
                  children: [
                    Text(
                      ApiConstants.lengthLabels[key]!,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : Colors.grey.shade300,
                      ),
                    ),
                    Text(
                      '${ApiConstants.lengthMinutes[key]!} min audio',
                      style: TextStyle(fontSize: 10, color: isSelected ? Colors.white70 : Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: 260,
          child: ElevatedButton.icon(
            onPressed: () {
              if (textController != null && textController!.text.trim().isNotEmpty) {
                ref.read(summaryProvider.notifier).generateFromText(
                  textController!.text.trim(),
                  summaryLength: selectedLength,
                );
              } else {
                final book = ref.read(summaryProvider).currentBook;
                if (book != null) {
                  ref.read(summaryProvider.notifier).generateFromTitle(book);
                }
              }
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generate Summary'),
          ),
        ),
      ],
    );
  }
}

// ─── LOADING ────────────────────────────────────────────────────────

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 56, height: 56,
            child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF6C63FF)),
          ),
          SizedBox(height: 24),
          Text('Crafting your summary...', style: TextStyle(color: Colors.grey, fontSize: 17)),
          SizedBox(height: 8),
          Text('Extracting key insights · Translating · Generating audio', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}

// ─── ERROR ──────────────────────────────────────────────────────────

class _ErrorState extends ConsumerWidget {
  final String error;

  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text('Something went wrong', style: TextStyle(color: Colors.red.shade300, fontSize: 18)),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.read(summaryProvider.notifier).reset(),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── SUMMARY VIEW ───────────────────────────────────────────────────

class _SummaryView extends ConsumerWidget {
  final SummaryModel summary;
  final bool showEnglish;
  final String bookTitle;
  final Map<String, dynamic>? qualityMetrics;
  final bool isRating;

  const _SummaryView({
    required this.summary,
    required this.showEnglish,
    required this.bookTitle,
    this.qualityMetrics,
    required this.isRating,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayText = showEnglish ? summary.englishSummary : summary.kannadaSummary;
    final langLabel = showEnglish ? 'English' : 'Kannada';
    final state = ref.watch(summaryProvider);
    final currentLength = state.currentBook?.summaryLength ?? 'detailed';
    final lengthLabel = ApiConstants.lengthLabels[currentLength] ?? '15 min';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bookTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('$langLabel · $lengthLabel', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                      ],
                    ),
                  ),
                  _LanguageToggle(showEnglish: showEnglish),
                ],
              ),
              const SizedBox(height: 16),
              if (qualityMetrics != null) _QualityCard(metrics: qualityMetrics!, isLoading: isRating),
              if (qualityMetrics != null) const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    displayText,
                    style: const TextStyle(fontSize: 16, height: 1.7, color: Colors.white70),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: TextButton.icon(
                    onPressed: () => ref.read(summaryProvider.notifier).reset(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Generate with different length'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── QUALITY CARD ───────────────────────────────────────────────────

class _QualityCard extends StatelessWidget {
  final Map<String, dynamic> metrics;
  final bool isLoading;

  const _QualityCard({required this.metrics, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final overall = (metrics['overall_score'] as num?)?.toInt() ?? 0;
    final coverage = (metrics['coverage'] as num?)?.toInt() ?? 0;
    final clarity = (metrics['clarity'] as num?)?.toInt() ?? 0;
    final coherence = (metrics['coherence'] as num?)?.toInt() ?? 0;
    final conciseness = (metrics['conciseness'] as num?)?.toInt() ?? 0;
    final engagement = (metrics['engagement'] as num?)?.toInt() ?? 0;
    final wordCount = (metrics['word_count'] as num?)?.toInt() ?? 0;
    final feedback = metrics['feedback'] as String? ?? '';
    final grade = _grade(overall);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_scoreColor(overall).withValues(alpha: 0.15), const Color(0xFF1E1E2C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _scoreColor(overall).withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _OverallScore(score: overall, grade: grade),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Summary Quality', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('$wordCount words · Grade $grade', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                    const SizedBox(height: 8),
                    Text(feedback, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _ScoreBar(label: 'Coverage', score: coverage),
          const SizedBox(height: 8),
          _ScoreBar(label: 'Clarity', score: clarity),
          const SizedBox(height: 8),
          _ScoreBar(label: 'Coherence', score: coherence),
          const SizedBox(height: 8),
          _ScoreBar(label: 'Conciseness', score: conciseness),
          const SizedBox(height: 8),
          _ScoreBar(label: 'Engagement', score: engagement),
        ],
      ),
    );
  }

  String _grade(int score) {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  Color _scoreColor(int score) {
    if (score >= 80) return const Color(0xFF4CAF50);
    if (score >= 60) return const Color(0xFFFFC107);
    return const Color(0xFFF44336);
  }
}

class _OverallScore extends StatelessWidget {
  final int score;
  final String grade;

  const _OverallScore({required this.score, required this.grade});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 72, height: 72,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score / 100.0),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 5,
                  backgroundColor: const Color(0xFF2A2A3E),
                  valueColor: AlwaysStoppedAnimation(_scoreColor(score)),
                );
              },
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              Text(grade, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _scoreColor(score))),
            ],
          ),
        ],
      ),
    );
  }

  Color _scoreColor(int s) {
    if (s >= 80) return const Color(0xFF4CAF50);
    if (s >= 60) return const Color(0xFFFFC107);
    return const Color(0xFFF44336);
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final int score;

  const _ScoreBar({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade400))),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score / 100.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: const Color(0xFF2A2A3E),
                  valueColor: AlwaysStoppedAnimation(_scoreColor(score)),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 32, child: Text('$score', style: TextStyle(fontSize: 12, color: Colors.grey.shade400))),
      ],
    );
  }

  Color _scoreColor(int s) {
    if (s >= 80) return const Color(0xFF4CAF50);
    if (s >= 60) return const Color(0xFFFFC107);
    return const Color(0xFFF44336);
  }
}

// ─── LANGUAGE TOGGLE ────────────────────────────────────────────────

class _LanguageToggle extends ConsumerWidget {
  final bool showEnglish;

  const _LanguageToggle({required this.showEnglish});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => ref.read(summaryProvider.notifier).toggleLanguage(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: !showEnglish ? const Color(0xFF6C63FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('ಕನ್ನಡ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
          GestureDetector(
            onTap: () => ref.read(summaryProvider.notifier).toggleLanguage(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: showEnglish ? const Color(0xFF6C63FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('EN', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
