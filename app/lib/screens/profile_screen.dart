import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../providers/summary_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              _ProfileHeader(),
              const SizedBox(height: 32),
              _SettingsList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.2),
          child: const Icon(Icons.person, size: 36, color: Color(0xFF6C63FF)),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Reader', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('kannada_summary_app', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}

class _SettingsList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: ListView(
        children: [
          _SettingTile(
            icon: Icons.speed,
            title: 'Default Summary Length',
            subtitle: ApiConstants.lengthLabels.values.join(' · '),
          ),
          _SettingTile(
            icon: Icons.language,
            title: 'Default Language',
            subtitle: 'Kannada (ಕನ್ನಡ)',
          ),
          _SettingTile(
            icon: Icons.download,
            title: 'Downloads',
            subtitle: 'Manage offline summaries',
          ),
          _SettingTile(
            icon: Icons.history,
            title: 'History',
            subtitle: 'Recently viewed summaries',
          ),
          _SettingTile(
            icon: Icons.info_outline,
            title: 'About',
            subtitle: 'Version 1.0.0',
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton(
              onPressed: () => ref.read(summaryProvider.notifier).reset(),
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
              child: const Text('Reset All Data'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6C63FF)),
      title: Text(title),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade600),
      onTap: () {},
    );
  }
}
