import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../providers/audio_provider.dart';
import '../providers/summary_provider.dart';

class AudioPlayerBar extends ConsumerStatefulWidget {
  const AudioPlayerBar({super.key});

  @override
  ConsumerState<AudioPlayerBar> createState() => _AudioPlayerBarState();
}

class _AudioPlayerBarState extends ConsumerState<AudioPlayerBar> {
  bool _initialized = false;
  bool _expanded = false;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initPlayer() async {
    if (_initialized) return;
    final player = ref.read(audioPlayerProvider);
    final url = ref.read(summaryProvider).summary?.audioUrl;
    if (url != null) {
      await player.setUrl(url);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(audioPlayerProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final speed = ref.watch(playbackSpeedProvider);
    final position = ref.watch(audioPositionProvider).value ?? Duration.zero;
    final duration = ref.watch(audioDurationProvider).value ?? Duration.zero;
    final summaryState = ref.watch(summaryProvider);
    final title = summaryState.currentBook?.title ?? 'Summary';

    if (_expanded) {
      return _ExpandedPlayer(
        player: player,
        isPlaying: isPlaying,
        speed: speed,
        position: position,
        duration: duration,
        title: title,
        onCollapse: () => setState(() => _expanded = false),
      );
    }

    return GestureDetector(
      onTap: () => setState(() => _expanded = true),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          border: Border(top: BorderSide(color: Color(0xFF2A2A3E))),
        ),
        child: Row(
          children: [
            IconButton(
              icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: const Color(0xFF6C63FF)),
              onPressed: () async {
                await _initPlayer();
                if (isPlaying) {
                  await player.pause();
                  ref.read(isPlayingProvider.notifier).state = false;
                } else {
                  await player.play();
                  ref.read(isPlayingProvider.notifier).state = true;
                }
              },
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(_formatDuration(position), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            Text('${speed}x', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_up, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$m:$s';
  }
}

class _ExpandedPlayer extends ConsumerWidget {
  final AudioPlayer player;
  final bool isPlaying;
  final double speed;
  final Duration position;
  final Duration duration;
  final String title;
  final VoidCallback onCollapse;

  const _ExpandedPlayer({
    required this.player,
    required this.isPlaying,
    required this.speed,
    required this.position,
    required this.duration,
    required this.title,
    required this.onCollapse,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = duration.inMilliseconds > 0 ? position.inMilliseconds / duration.inMilliseconds : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        border: Border(top: BorderSide(color: Color(0xFF2A2A3E))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              GestureDetector(
                onTap: onCollapse,
                child: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (v) => player.seek(Duration(milliseconds: (v * duration.inMilliseconds).toInt())),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SpeedButton(speed: 0.75, current: speed),
              _SpeedButton(speed: 1.0, current: speed),
              _SpeedButton(speed: 1.25, current: speed),
              _SpeedButton(speed: 1.5, current: speed),
              _SpeedButton(speed: 2.0, current: speed),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.replay_10),
                onPressed: () => player.seek(position - const Duration(seconds: 10)),
              ),
              IconButton(
                iconSize: 48,
                icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: const Color(0xFF6C63FF)),
                onPressed: () async {
                  if (isPlaying) {
                    await player.pause();
                    ref.read(isPlayingProvider.notifier).state = false;
                  } else {
                    await player.play();
                    ref.read(isPlayingProvider.notifier).state = true;
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.forward_30),
                onPressed: () => player.seek(position + const Duration(seconds: 30)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpeedButton extends ConsumerWidget {
  final double speed;
  final double current;

  const _SpeedButton({required this.speed, required this.current});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = speed == current;
    return GestureDetector(
      onTap: () {
        ref.read(audioPlayerProvider).setSpeed(speed);
        ref.read(playbackSpeedProvider.notifier).state = speed;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF6C63FF) : const Color(0xFF2A2A3E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text('${speed}x', style: TextStyle(fontSize: 12, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }
}
