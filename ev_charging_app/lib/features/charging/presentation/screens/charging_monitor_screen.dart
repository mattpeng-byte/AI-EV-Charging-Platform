import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/models/charging_session.dart';

class ChargingMonitorScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const ChargingMonitorScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ChargingMonitorScreen> createState() =>
      _ChargingMonitorScreenState();
}

class _ChargingMonitorScreenState
    extends ConsumerState<ChargingMonitorScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _pollTimer;

  // Simulated live session state
  int _currentSoc = 30;
  int _targetSoc = 80;
  double _energyKwh = 0.0;
  double _costNtd = 0.0;
  int _elapsedMinutes = 0;
  SessionStatus _status = SessionStatus.charging;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Poll session status every 10 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _updateSession();
    });
  }

  void _updateSession() {
    if (!mounted) return;
    setState(() {
      _elapsedMinutes += 1; // ~10s tick simulated as 1 min progress
      _currentSoc = (_currentSoc + 2).clamp(0, _targetSoc);
      _energyKwh += 0.3;
      _costNtd = _energyKwh * 3.5;

      if (_currentSoc >= _targetSoc) {
        _status = SessionStatus.completed;
        _pollTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _status == SessionStatus.completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('充電中'),
        automaticallyImplyLeading: false,
        actions: [
          if (isCompleted)
            TextButton(
              onPressed: () => context.go('/map'),
              child: const Text('完成', style: TextStyle(color: AppTheme.primaryGreen)),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // SOC ring
            _SocRing(
              current: _currentSoc,
              target: _targetSoc,
              isCompleted: isCompleted,
              pulseAnimation: _pulseController,
            ),

            const SizedBox(height: 32),

            // Live stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCard(
                  icon: Icons.bolt,
                  label: '充電電量',
                  value: _energyKwh.toKwh(),
                  color: AppTheme.accentBlue,
                ),
                _StatCard(
                  icon: Icons.attach_money,
                  label: '目前費用',
                  value: _costNtd.toNtd(),
                  color: Colors.amber[700]!,
                ),
                _StatCard(
                  icon: Icons.timer,
                  label: '已充時間',
                  value: _elapsedMinutes.toMinuteLabel(),
                  color: AppTheme.primaryGreen,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Status message
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.primaryGreen.withOpacity(0.1)
                    : AppTheme.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isCompleted ? Icons.check_circle : Icons.electric_bolt,
                    color: isCompleted
                        ? AppTheme.primaryGreen
                        : AppTheme.accentBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isCompleted
                        ? '充電完成！電量已達 $_targetSoc%'
                        : '正在充電中... 目標 $_targetSoc%',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? AppTheme.primaryGreen
                          : AppTheme.accentBlue,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            if (!isCompleted)
              OutlinedButton.icon(
                onPressed: _showStopConfirmation,
                icon: const Icon(Icons.stop_circle_outlined,
                    color: AppTheme.errorRed),
                label: const Text('停止充電',
                    style: TextStyle(color: AppTheme.errorRed)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: AppTheme.errorRed),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showStopConfirmation() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('確認停止充電'),
        content: const Text('確定要提前停止充電嗎？將按實際用電量收費。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('繼續充電'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _status = SessionStatus.completed);
              _pollTimer?.cancel();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed),
            child: const Text('停止'),
          ),
        ],
      ),
    );
  }
}

class _SocRing extends StatelessWidget {
  final int current;
  final int target;
  final bool isCompleted;
  final AnimationController pulseAnimation;

  const _SocRing({
    required this.current,
    required this.target,
    required this.isCompleted,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseAnimation,
      builder: (_, __) {
        final pulse = isCompleted
            ? 1.0
            : 1.0 + 0.03 * (pulseAnimation.value < 0.5
                ? pulseAnimation.value * 2
                : (1 - pulseAnimation.value) * 2);
        return Transform.scale(
          scale: pulse,
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: current / 100,
                    strokeWidth: 16,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted
                          ? AppTheme.primaryGreen
                          : AppTheme.accentBlue,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$current%',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '目標 $target%',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
