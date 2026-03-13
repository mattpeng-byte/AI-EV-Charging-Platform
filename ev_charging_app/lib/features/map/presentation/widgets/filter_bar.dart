import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/repositories/station_repository.dart';

class FilterBar extends StatefulWidget {
  final ValueChanged<StationFilter> onFilterChanged;
  const FilterBar({super.key, required this.onFilterChanged});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  bool _availableOnly = false;
  String? _selectedPower;

  final List<String> _powerOptions = ['全部', '7kW', '11kW', '22kW'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _FilterChip(
            label: '可用中',
            selected: _availableOnly,
            icon: Icons.check_circle_outline,
            onTap: () {
              setState(() => _availableOnly = !_availableOnly);
              _notify();
            },
          ),
          const SizedBox(width: 8),
          ..._powerOptions.map((power) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterChip(
                  label: power,
                  selected: _selectedPower == power,
                  icon: Icons.flash_on,
                  onTap: () {
                    setState(() => _selectedPower =
                        _selectedPower == power ? null : power);
                    _notify();
                  },
                ),
              )),
        ],
      ),
    );
  }

  void _notify() {
    widget.onFilterChanged(StationFilter(
      availableOnly: _availableOnly,
      minPowerKw: _selectedPower != null && _selectedPower != '全部'
          ? double.tryParse(_selectedPower!.replaceAll('kW', ''))
          : null,
    ));
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : Colors.grey[700],
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
