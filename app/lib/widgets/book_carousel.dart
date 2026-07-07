import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/book_model.dart';
import '../providers/navigation_provider.dart';
import '../providers/summary_provider.dart';

class BookCarousel extends ConsumerWidget {
  final String title;
  final List<BookModel> books;

  const BookCarousel({super.key, required this.title, required this.books});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final book = books[index];
              return _BookCard(book: book);
            },
          ),
        ),
      ],
    );
  }
}

class _BookCard extends ConsumerWidget {
  final BookModel book;
  const _BookCard({required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(summaryProvider.notifier).setBook(book);
        ref.read(currentTabProvider.notifier).state = 2;
      },
      child: SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: book.coverImage,
                  width: 130,
                  height: 165,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: const Color(0xFF2A2A3E)),
                errorWidget: (_, _, _) => Container(
                  color: const Color(0xFF2A2A3E),
                  child: const Icon(Icons.book, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
