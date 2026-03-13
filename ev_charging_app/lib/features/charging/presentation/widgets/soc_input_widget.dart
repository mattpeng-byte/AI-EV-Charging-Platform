import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SocInputWidget extends StatelessWidget {
  final int currentSoc;
  final int targetSoc;
  final ValueChanged<int> onCurrentChanged;
  final ValueChanged<int> onTargetChanged;

  const SocInputWidget({
    super.key,
    required this.currentSoc,
    required this.targetSoc,
    required this.onCurrentChanged,
    required this.onTargetChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SocSlider(
              label: '目前電量',
              value: currentSoc,
              min: 0,
              max: targetSoc - 5,
              color: AppTheme.errorRed,
              onChanged: onCurrentChanged,
            ),
            const SizedBox(height: 16),
            _SocSlider(
              label: '目標電量',
              value: targetSoc,
              min: currentSoc + 5,
              max: 100,
              color: AppTheme.primaryGreen,
              onChanged: onTargetChanged,
            ),
            const SizedBox(height: 12),
            _BatteryBar(currentSoc: currentSoc, targetSoc: targetSoc),
          ],
        ),
      ),
    );
  }
}

class _SocSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final Color color;
  final ValueChanged<int> onChanged;

  const _SocSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              '$value%',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 16,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(activeTrackColor: color, thumbColor: color),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

class _BatteryBar extends StatelessWidget {
  final int currentSoc;
  final int targetSoc;

  const _BatteryBar({required this.currentSoc, required this.targetSoc});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('電量視覺化', style: TextStyle(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Container(height: 24, color: Colors.grey[200]),
              FractionallySizedBox(
                widthFactor: currentSoc / 100,
                child: Container(height: 24, color: AppTheme.errorRed),
              ),
              FractionallySizedBox(
                widthFactor: targetSoc / 100,
                child: Container(
                  height: 24,
                  color: AppTheme.primaryGreen.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('現在 $currentSoc%',
                style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
            Text('目標 $targetSoc%',
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.primaryGreen)),
          ],
        ),
      ],
    );
  }
}
