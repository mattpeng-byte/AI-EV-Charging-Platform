import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/charging_station.dart';
import '../../../../shared/models/charging_session.dart';
import '../providers/charging_provider.dart';
import '../widgets/soc_input_widget.dart';
import '../widgets/queue_chart_widget.dart';
import '../../data/models/ad_model.dart';

class ChargingDetailScreen extends ConsumerStatefulWidget {
  final String stationId;
  const ChargingDetailScreen({super.key, required this.stationId});

  @override
  ConsumerState<ChargingDetailScreen> createState() =>
      _ChargingDetailScreenState();
}

class _ChargingDetailScreenState
    extends ConsumerState<ChargingDetailScreen> {
  int _currentSoc = 20;
  int _targetSoc = 80;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chargingProvider.notifier).loadStation(widget.stationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chargingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('充電站詳情')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.station == null
              ? const Center(child: Text('無法載入充電站資訊'))
              : _buildContent(context, state),
    );
  }

  Widget _buildContent(BuildContext context, ChargingState state) {
    final station = state.station!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Station header
          _StationHeader(station: station),
          const SizedBox(height: 20),

          // Queue prediction chart
          if (state.queuePrediction != null) ...[
            _SectionTitle('排隊預估（未來60分鐘）'),
            const SizedBox(height: 12),
            QueueChartWidget(prediction: state.queuePrediction!),
            const SizedBox(height: 20),
          ],

          // SOC input & estimate
          _SectionTitle('充電時間估算'),
          const SizedBox(height: 12),
          SocInputWidget(
            currentSoc: _currentSoc,
            targetSoc: _targetSoc,
            onCurrentChanged: (v) => setState(() => _currentSoc = v),
            onTargetChanged: (v) => setState(() => _targetSoc = v),
          ),
          const SizedBox(height: 12),

          if (state.estimate != null)
            _EstimateCard(
              estimate: state.estimate!,
              onEstimateRequest: () => ref
                  .read(chargingProvider.notifier)
                  .calculateEstimate(
                    stationId: widget.stationId,
                    currentSoc: _currentSoc,
                    targetSoc: _targetSoc,
                  ),
            )
          else
            ElevatedButton(
              onPressed: () =>
                  ref.read(chargingProvider.notifier).calculateEstimate(
                        stationId: widget.stationId,
                        currentSoc: _currentSoc,
                        targetSoc: _targetSoc,
                      ),
              child: const Text('計算充電時間'),
            ),

          const SizedBox(height: 20),

          // AI Ad banner (shown when estimate > 30 min)
          if (state.estimate != null &&
              state.estimate!.estimatedMinutes >= 30 &&
              state.ad != null)
            _AdBanner(ad: state.ad!),

          const SizedBox(height: 24),

          // Start charging button
          ElevatedButton.icon(
            onPressed: station.availablePorts > 0
                ? () => context.push('/payment')
                : null,
            icon: const Icon(Icons.power),
            label: Text(
              station.availablePorts > 0 ? '開始充電並付款' : '目前無可用充電樁',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: station.availablePorts > 0
                  ? AppTheme.primaryGreen
                  : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _StationHeader extends StatelessWidget {
  final ChargingStation station;
  const _StationHeader({required this.station});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.ev_station,
                    color: AppTheme.primaryGreen, size: 28),
                const SizedBox(width: 12),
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
                      Text(
                        station.address,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem('可用', '${station.availablePorts}/${station.totalPorts}',
                    AppTheme.primaryGreen),
                _StatItem('功率', '${station.powerKw.toInt()} kW',
                    AppTheme.accentBlue),
                _StatItem('費率',
                    'NT\$${station.pricePerKwh.toStringAsFixed(1)}/度',
                    Colors.amber[700]!),
                _StatItem('等待',
                    '${station.estimatedWaitMinutes} 分',
                    station.estimatedWaitMinutes < 15
                        ? AppTheme.primaryGreen
                        : AppTheme.warningOrange),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
              fontWeight: FontWeight.w700, color: color, fontSize: 15),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _EstimateCard extends StatelessWidget {
  final ChargingEstimate estimate;
  final VoidCallback onEstimateRequest;
  const _EstimateCard(
      {required this.estimate, required this.onEstimateRequest});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.primaryGreen.withOpacity(0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _EstimateItem(
                  Icons.timer,
                  '${estimate.estimatedMinutes} 分鐘',
                  '預計充電時間',
                  AppTheme.primaryGreen,
                ),
                _EstimateItem(
                  Icons.attach_money,
                  'NT\$${estimate.estimatedCostNtd.toStringAsFixed(0)}',
                  '預估費用',
                  Colors.amber[700]!,
                ),
                _EstimateItem(
                  Icons.bolt,
                  '${estimate.estimatedEnergyKwh.toStringAsFixed(1)} kWh',
                  '充電電量',
                  AppTheme.accentBlue,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'SOC: ${estimate.startSoc}% → ${estimate.targetSoc}%',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstimateItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _EstimateItem(this.icon, this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w700, color: color, fontSize: 16)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

class _AdBanner extends StatelessWidget {
  final AdModel ad;
  const _AdBanner({required this.ad});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange[300]!, Colors.deepOrange[400]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer, color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    ad.description,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                '查看',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}
