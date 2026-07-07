import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../data/mock_books.dart';
import '../providers/navigation_provider.dart';
import '../providers/summary_provider.dart';
import '../widgets/book_carousel.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = mockBooks.isNotEmpty ? mockBooks.first : null;
    final trending = mockBooks.take(3).toList();
    final selfGrowth = mockBooks.length > 3 ? mockBooks.skip(3).toList() : mockBooks;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Discover', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Summaries in Kannada', style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
              const SizedBox(height: 24),
              if (hero != null) _HeroCard(book: hero),
              const SizedBox(height: 32),
              BookCarousel(title: 'Trending', books: trending),
              const SizedBox(height: 28),
              BookCarousel(title: 'Self Growth', books: selfGrowth),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends ConsumerWidget {
  final BookModel book;
  const _HeroCard({required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(summaryProvider.notifier).setBook(book);
        ref.read(currentTabProvider.notifier).state = 2;
      },
      child: Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: NetworkImage(book.coverImage),
            fit: BoxFit.cover,
            onError: (_, _) {},
          ),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.black.withValues(alpha: 0.75), Colors.transparent],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text('${book.minutes} min', style: TextStyle(color: Colors.grey.shade300)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
