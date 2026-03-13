import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/charging_station.dart';

class StationBottomSheet extends StatelessWidget {
  final ChargingStation station;
  final VoidCallback onNavigate;
  final VoidCallback onDetails;

  const StationBottomSheet({
    super.key,
    required this.station,
    required this.onNavigate,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      station.operator,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: station.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _InfoTile(
                icon: Icons.electric_bolt,
                value: '${station.availablePorts}/${station.totalPorts}',
                label: '可用樁',
                color: station.availablePorts > 0
                    ? AppTheme.primaryGreen
                    : AppTheme.errorRed,
              ),
              _InfoTile(
                icon: Icons.schedule,
                value: station.estimatedWaitMinutes > 0
                    ? '${station.estimatedWaitMinutes}分'
                    : '無需等待',
                label: '預估等待',
                color: AppTheme.accentBlue,
              ),
              _InfoTile(
                icon: Icons.attach_money,
                value: 'NT\$${station.pricePerKwh.toStringAsFixed(1)}',
                label: '每度電',
                color: Colors.amber[700]!,
              ),
              _InfoTile(
                icon: Icons.flash_on,
                value: '${station.powerKw.toInt()}kW',
                label: '功率',
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  station.address,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
              if (station.distanceKm > 0)
                Text(
                  '${station.distanceKm.toStringAsFixed(1)} km',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onNavigate,
                  icon: const Icon(Icons.navigation),
                  label: const Text('導航前往'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onDetails,
                  icon: const Icon(Icons.ev_station),
                  label: const Text('開始充電'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final StationStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case StationStatus.available:
        color = AppTheme.primaryGreen;
        label = '可用';
        break;
      case StationStatus.busy:
        color = AppTheme.warningOrange;
        label = '忙碌';
        break;
      case StationStatus.offline:
        color = Colors.grey;
        label = '離線';
        break;
      case StationStatus.maintenance:
        color = AppTheme.errorRed;
        label = '維護中';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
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
