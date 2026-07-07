import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';
import '../providers/summary_provider.dart';
import '../widgets/audio_player_bar.dart';
import 'discover_screen.dart';
import 'library_screen.dart';
import 'reader_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends ConsumerWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabProvider);
    final hasAudio = ref.watch(summaryProvider.select((s) => s.summary?.audioUrl != null));

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          DiscoverScreen(),
          LibraryScreen(),
          ReaderScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasAudio) const AudioPlayerBar(),
          BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (i) => ref.read(currentTabProvider.notifier).state = i,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Discover'),
              BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Library'),
              BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Reader'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ],
      ),
    );
  }
}
