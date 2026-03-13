import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('個人設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Avatar & name
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryGreen,
                    child: Text(
                      authState.user?.displayName?.substring(0, 1) ?? 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authState.user?.displayName ?? '使用者',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        authState.user?.phoneNumber ?? '',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Charging history section
          _SectionHeader('充電紀錄'),
          _ListTile(
            icon: Icons.history,
            title: '充電歷史',
            onTap: () {},
          ),
          _ListTile(
            icon: Icons.receipt_long,
            title: '交易記錄',
            onTap: () {},
          ),

          const SizedBox(height: 8),
          _SectionHeader('車輛設定'),
          _ListTile(
            icon: Icons.electric_car,
            title: '我的車輛',
            subtitle: 'Tesla Model 3 · CCS2',
            onTap: () {},
          ),

          const SizedBox(height: 8),
          _SectionHeader('通知設定'),
          _SwitchTile(
            icon: Icons.notifications_outlined,
            title: '充電完成通知',
            value: true,
            onChanged: (_) {},
          ),
          _SwitchTile(
            icon: Icons.local_offer_outlined,
            title: 'AI 廣告推播',
            value: true,
            onChanged: (_) {},
          ),
          _SwitchTile(
            icon: Icons.warning_amber_outlined,
            title: '斷電/故障通知',
            value: true,
            onChanged: (_) {},
          ),

          const SizedBox(height: 8),
          _SectionHeader('其他'),
          _ListTile(
            icon: Icons.language,
            title: '語言',
            subtitle: '繁體中文',
            onTap: () {},
          ),
          _ListTile(
            icon: Icons.privacy_tip_outlined,
            title: '隱私設定',
            onTap: () {},
          ),
          _ListTile(
            icon: Icons.help_outline,
            title: '客服中心',
            onTap: () {},
          ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout, color: AppTheme.errorRed),
            label: const Text('登出',
                style: TextStyle(color: AppTheme.errorRed)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.errorRed),
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey[500],
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ListTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryGreen),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: SwitchListTile(
        secondary: Icon(icon, color: AppTheme.primaryGreen),
        title: Text(title),
        value: value,
        activeColor: AppTheme.primaryGreen,
        onChanged: onChanged,
      ),
    );
  }
}
