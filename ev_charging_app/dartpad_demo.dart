import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const EVChargingApp());

// ─── Theme ────────────────────────────────────────────────────────────────────

const kGreen = Color(0xFF00C853);
const kBlue = Color(0xFF2196F3);
const kOrange = Color(0xFFFF6D00);
const kRed = Color(0xFFD32F2F);
const kGrey = Color(0xFFF5F5F5);

// ─── Mock Data ────────────────────────────────────────────────────────────────

class Station {
  final String id, name, operator, address;
  final int total, available, waitMin;
  final double powerKw, priceKwh, distKm;
  final bool isAvailable;
  const Station({
    required this.id,
    required this.name,
    required this.operator,
    required this.address,
    required this.total,
    required this.available,
    required this.waitMin,
    required this.powerKw,
    required this.priceKwh,
    required this.distKm,
    required this.isAvailable,
  });
}

final mockStations = [
  const Station(
    id: '1', name: '台電北門充電站', operator: '台灣電力', address: '台北市中正區北門路一段',
    total: 6, available: 3, waitMin: 0, powerKw: 22, priceKwh: 3.5, distKm: 0.4, isAvailable: true,
  ),
  const Station(
    id: '2', name: 'U-POWER 西門站', operator: 'U-POWER', address: '台北市萬華區西門町',
    total: 4, available: 1, waitMin: 12, powerKw: 11, priceKwh: 4.2, distKm: 1.1, isAvailable: true,
  ),
  const Station(
    id: '3', name: '全家便利超充站', operator: '全家FamilyMart', address: '台北市信義區信義路五段',
    total: 8, available: 0, waitMin: 28, powerKw: 22, priceKwh: 3.8, distKm: 2.3, isAvailable: false,
  ),
  const Station(
    id: '4', name: 'TESLA 超充 101', operator: 'Tesla', address: '台北市信義區市府路45號',
    total: 12, available: 7, waitMin: 0, powerKw: 150, priceKwh: 7.0, distKm: 2.7, isAvailable: true,
  ),
  const Station(
    id: '5', name: 'eTreego 南港站', operator: 'eTreego', address: '台北市南港區研究院路',
    total: 4, available: 2, waitMin: 5, powerKw: 22, priceKwh: 3.6, distKm: 3.5, isAvailable: true,
  ),
];

// Mock LSTM queue prediction data (wait minutes per 5-min slot)
final mockQueueData = [0, 0, 2, 5, 8, 12, 18, 22, 20, 15, 10, 5];

// ─── App Root ─────────────────────────────────────────────────────────────────

class EVChargingApp extends StatelessWidget {
  const EVChargingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EV 充電平台',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
        scaffoldBackgroundColor: kGrey,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          color: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kGreen, width: 2)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ─── Login Screen ─────────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;

  void _sendOtp() {
    if (_phoneCtrl.text.length < 10) return;
    setState(() => _otpSent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('驗證碼已發送（Demo：輸入 123456）'),
        backgroundColor: kGreen,
      ),
    );
  }

  void _login() async {
    if (_otpCtrl.text != '123456') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('驗證碼錯誤，請輸入 123456（Demo）'),
          backgroundColor: kRed,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: kGreen,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                              color: kGreen.withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      child: const Icon(Icons.ev_station,
                          color: Colors.white, size: 52),
                    ),
                    const SizedBox(height: 20),
                    const Text('EV 充電平台',
                        style: TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('智能充電，輕鬆出行',
                        style: TextStyle(
                            fontSize: 15, color: Colors.grey[500])),
                  ],
                ),
              ),
              const SizedBox(height: 52),
              const Text('手機號碼',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '09XXXXXXXX',
                        prefixIcon: Icon(Icons.phone_android),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _otpSent ? null : _sendOtp,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(100, 52),
                      backgroundColor: _otpSent ? Colors.grey : kGreen,
                    ),
                    child: Text(_otpSent ? '已發送' : '取得驗證碼'),
                  ),
                ],
              ),
              if (_otpSent) ...[
                const SizedBox(height: 16),
                const Text('驗證碼',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '輸入 6 位驗證碼（Demo: 123456）',
                    prefixIcon: Icon(Icons.lock_outline),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('登入'),
                ),
              ],
              const SizedBox(height: 28),
              const Row(children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text('或', style: TextStyle(color: Colors.grey)),
                ),
                Expanded(child: Divider()),
              ]),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                ),
                icon: const Icon(Icons.work_outline,
                    color: Color(0xFF0A66C2)),
                label: const Text('使用 LinkedIn 登入（AI 專業驗證）',
                    style: TextStyle(color: Color(0xFF0A66C2))),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(color: Color(0xFF0A66C2)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Main Screen (Bottom Nav) ─────────────────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  final _screens = const [MapScreen(), PaymentHistoryScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: kGreen.withOpacity(0.15),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: kGreen),
            label: '充電地圖',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_outlined),
            selectedIcon: Icon(Icons.receipt, color: kGreen),
            label: '付款記錄',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: kGreen),
            label: '個人',
          ),
        ],
      ),
    );
  }
}

// ─── Map Screen ───────────────────────────────────────────────────────────────

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _availableOnly = false;
  String _search = '';

  List<Station> get _filtered => mockStations.where((s) {
        if (_availableOnly && !s.isAvailable) return false;
        if (_search.isNotEmpty &&
            !s.name.contains(_search) &&
            !s.address.contains(_search)) return false;
        return true;
      }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('附近充電站'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => setState(() => _availableOnly = !_availableOnly),
          )
        ],
      ),
      body: Column(
        children: [
          // Map placeholder
          Container(
            height: 200,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.map, color: Colors.white54, size: 48),
                      const SizedBox(height: 8),
                      const Text('台北市地圖',
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      Text('${_filtered.length} 個充電站',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
                // Mock station dots
                ..._filtered.asMap().entries.map((e) {
                  final rand = Random(e.key * 17);
                  return Positioned(
                    left: 40.0 + rand.nextDouble() * 200,
                    top: 30.0 + rand.nextDouble() * 120,
                    child: GestureDetector(
                      onTap: () => _openStation(e.value),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: e.value.isAvailable ? kGreen : kOrange,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(0, 2))
                          ],
                        ),
                        child: const Icon(Icons.ev_station,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Search + filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: '搜尋充電站...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('可用中'),
                  selected: _availableOnly,
                  selectedColor: kGreen.withOpacity(0.2),
                  onSelected: (v) =>
                      setState(() => _availableOnly = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Station list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filtered.length,
              itemBuilder: (ctx, i) =>
                  StationCard(station: _filtered[i],
                      onTap: () => _openStation(_filtered[i])),
            ),
          ),
        ],
      ),
    );
  }

  void _openStation(Station station) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => ChargingDetailScreen(station: station)),
    );
  }
}

// ─── Station Card ─────────────────────────────────────────────────────────────

class StationCard extends StatelessWidget {
  final Station station;
  final VoidCallback onTap;
  const StationCard({super.key, required this.station, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: station.isAvailable
                          ? kGreen.withOpacity(0.12)
                          : kOrange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.ev_station,
                        color: station.isAvailable ? kGreen : kOrange,
                        size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(station.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        Text(station.operator,
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ),
                  _StatusBadge(available: station.isAvailable,
                      label: station.isAvailable ? '可用' : '忙碌'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                      icon: Icons.power,
                      label: '${station.available}/${station.total}',
                      color: station.available > 0 ? kGreen : kRed),
                  const SizedBox(width: 8),
                  _InfoChip(
                      icon: Icons.schedule,
                      label: station.waitMin > 0
                          ? '等 ${station.waitMin} 分'
                          : '立即充',
                      color: station.waitMin == 0 ? kGreen : kOrange),
                  const SizedBox(width: 8),
                  _InfoChip(
                      icon: Icons.flash_on,
                      label: '${station.powerKw.toInt()} kW',
                      color: kBlue),
                  const Spacer(),
                  Text('${station.distKm} km',
                      style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 13, color: Colors.grey),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(station.address,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Text('NT\$${station.priceKwh}/度',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber[700],
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Charging Detail Screen ───────────────────────────────────────────────────

class ChargingDetailScreen extends StatefulWidget {
  final Station station;
  const ChargingDetailScreen({super.key, required this.station});
  @override
  State<ChargingDetailScreen> createState() =>
      _ChargingDetailScreenState();
}

class _ChargingDetailScreenState extends State<ChargingDetailScreen> {
  int _currentSoc = 25;
  int _targetSoc = 80;

  int get _estMin =>
      ((_targetSoc - _currentSoc) / 100.0 * 60 / widget.station.powerKw * 60)
          .round()
          .clamp(1, 300);

  double get _estCost =>
      (_targetSoc - _currentSoc) / 100.0 * 60 * widget.station.priceKwh;

  bool get _showAd => _estMin >= 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.station.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Station stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem('可用樁',
                            '${widget.station.available}/${widget.station.total}',
                            kGreen),
                        _StatItem('功率',
                            '${widget.station.powerKw.toInt()} kW', kBlue),
                        _StatItem('費率',
                            'NT\$${widget.station.priceKwh}/度',
                            Colors.amber[700]!),
                        _StatItem('等待',
                            '${widget.station.waitMin} 分',
                            widget.station.waitMin == 0 ? kGreen : kOrange),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Queue chart
            const _SectionTitle('AI 排隊預估（未來 60 分鐘）'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 100,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: mockQueueData.asMap().entries.map((e) {
                          final maxWait = mockQueueData
                              .reduce((a, b) => a > b ? a : b);
                          final h = maxWait == 0
                              ? 0.0
                              : e.value / maxWait * 80;
                          final time =
                              DateTime.now().add(Duration(minutes: e.key * 5));
                          final label =
                              '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text('${e.value}',
                                      style: const TextStyle(
                                          fontSize: 8, color: Colors.grey)),
                                  const SizedBox(height: 2),
                                  Container(
                                    height: h + 4,
                                    decoration: BoxDecoration(
                                      color: e.value == 0
                                          ? kGreen
                                          : e.value < 10
                                              ? Colors.lightGreen
                                              : e.value < 20
                                                  ? kOrange
                                                  : kRed,
                                      borderRadius:
                                          BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    e.key % 2 == 0
                                        ? label.substring(0, 5)
                                        : '',
                                    style: const TextStyle(
                                        fontSize: 7, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      _LegendDot(kGreen, '無等待'),
                      const SizedBox(width: 12),
                      _LegendDot(kOrange, '中等'),
                      const SizedBox(width: 12),
                      _LegendDot(kRed, '壅塞'),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // SOC input
            const _SectionTitle('充電時間估算'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _SocSlider(
                      label: '目前電量',
                      value: _currentSoc,
                      color: kRed,
                      max: _targetSoc - 5,
                      onChanged: (v) => setState(() => _currentSoc = v),
                    ),
                    const SizedBox(height: 12),
                    _SocSlider(
                      label: '目標電量',
                      value: _targetSoc,
                      color: kGreen,
                      min: _currentSoc + 5,
                      onChanged: (v) => setState(() => _targetSoc = v),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          Container(height: 20, color: Colors.grey[200]),
                          FractionallySizedBox(
                            widthFactor: _targetSoc / 100,
                            child: Container(
                                height: 20,
                                color: kGreen.withOpacity(0.3)),
                          ),
                          FractionallySizedBox(
                            widthFactor: _currentSoc / 100,
                            child: Container(height: 20, color: kRed),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Estimate result
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kGreen.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _EstItem(Icons.timer, _formatMin(_estMin), '充電時間', kGreen),
                  _EstItem(Icons.attach_money,
                      'NT\$${_estCost.toStringAsFixed(0)}', '預估費用',
                      Colors.amber[700]!),
                  _EstItem(Icons.bolt,
                      '${((_targetSoc - _currentSoc) / 100.0 * 60).toStringAsFixed(1)} kWh',
                      '充電電量', kBlue),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // AI Ad banner
            if (_showAd)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8F00), Color(0xFFE65100)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_offer,
                        color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('充電時間充裕！AI 推薦附近美食',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          Text(
                              '步行 3 分鐘 · 麥當勞 85 折優惠（充電 $_estMin 分鐘）',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('查看',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: widget.station.isAvailable
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                PaymentScreen(station: widget.station,
                                    estimateMin: _estMin,
                                    estimateCost: _estCost)),
                      )
                  : null,
              icon: const Icon(Icons.power),
              label: Text(widget.station.isAvailable
                  ? '開始充電並付款'
                  : '目前無可用充電樁'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: widget.station.isAvailable
                      ? kGreen
                      : Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMin(int m) {
    if (m < 60) return '$m 分';
    return '${m ~/ 60}h ${m % 60}m';
  }
}

// ─── Payment Screen ───────────────────────────────────────────────────────────

class PaymentScreen extends StatefulWidget {
  final Station station;
  final int estimateMin;
  final double estimateCost;
  const PaymentScreen(
      {super.key,
      required this.station,
      required this.estimateMin,
      required this.estimateCost});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _method = 0; // 0=LINE Pay, 1=Apple Pay, 2=信用卡
  bool _processing = false;

  final _methods = [
    {'icon': Icons.chat, 'label': 'LINE Pay', 'color': Color(0xFF00B900)},
    {'icon': Icons.apple, 'label': 'Apple Pay', 'color': Colors.black},
    {
      'icon': Icons.credit_card,
      'label': '信用卡',
      'color': Color(0xFF2196F3)
    },
  ];

  void _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) => ChargingMonitorScreen(
              station: widget.station,
              estimateMin: widget.estimateMin,
              cost: widget.estimateCost)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('確認付款')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _OrderRow('充電站', widget.station.name),
                    _OrderRow('充電站業者', widget.station.operator),
                    const Divider(),
                    _OrderRow('充電時間', '約 ${widget.estimateMin} 分鐘'),
                    _OrderRow('費率',
                        'NT\$${widget.station.priceKwh}/度'),
                    const Divider(),
                    _OrderRow(
                        '預估費用',
                        'NT\$${widget.estimateCost.toStringAsFixed(0)}',
                        highlight: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('選擇付款方式',
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            ..._methods.asMap().entries.map((e) {
              final selected = _method == e.key;
              final color = e.value['color'] as Color;
              return GestureDetector(
                onTap: () => setState(() => _method = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withOpacity(0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: selected
                            ? color
                            : Colors.grey[200]!,
                        width: selected ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Icon(e.value['icon'] as IconData, color: color),
                      const SizedBox(width: 12),
                      Text(e.value['label'] as String,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected ? color : Colors.black87)),
                      const Spacer(),
                      if (selected)
                        Icon(Icons.check_circle, color: color, size: 20),
                    ],
                  ),
                ),
              );
            }),
            const Spacer(),
            ElevatedButton(
              onPressed: _processing ? null : _pay,
              child: _processing
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(
                      '確認付款 NT\$${widget.estimateCost.toStringAsFixed(0)}'),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('付款後即啟動充電，系統將自動結算實際用電量',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400])),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Charging Monitor Screen ──────────────────────────────────────────────────

class ChargingMonitorScreen extends StatefulWidget {
  final Station station;
  final int estimateMin;
  final double cost;
  const ChargingMonitorScreen(
      {super.key,
      required this.station,
      required this.estimateMin,
      required this.cost});
  @override
  State<ChargingMonitorScreen> createState() =>
      _ChargingMonitorScreenState();
}

class _ChargingMonitorScreenState extends State<ChargingMonitorScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  int _soc = 25;
  double _energy = 0;
  double _cost = 0;
  int _elapsed = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
    // Simulate charging progress every 1 second
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _elapsed++;
        _soc = (_soc + 1).clamp(0, 80);
        _energy += 0.18;
        _cost = _energy * widget.station.priceKwh;
        if (_soc >= 80) _done = true;
      });
      return !_done;
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('充電中'),
        automaticallyImplyLeading: false,
        actions: [
          if (_done)
            TextButton(
              onPressed: () => Navigator.of(context)
                  .popUntil((r) => r.isFirst),
              child: const Text('完成',
                  style: TextStyle(color: kGreen, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Animated SOC ring
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) {
                final s = _done
                    ? 1.0
                    : 1.0 + 0.025 * sin(_pulse.value * 2 * pi);
                return Transform.scale(
                  scale: s,
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: _soc / 100,
                            strokeWidth: 14,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                                _done ? kGreen : kBlue),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$_soc%',
                                style: const TextStyle(
                                    fontSize: 52,
                                    fontWeight: FontWeight.w800)),
                            Text(_done ? '充電完成！' : '充電中...',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: _done ? kGreen : kBlue,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MonitorStat(Icons.bolt, '${_energy.toStringAsFixed(1)} kWh',
                    '充電電量', kBlue),
                _MonitorStat(Icons.attach_money,
                    'NT\$${_cost.toStringAsFixed(0)}', '目前費用',
                    Colors.amber[700]!),
                _MonitorStat(Icons.timer, '$_elapsed 秒', '已充時間', kGreen),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: (_done ? kGreen : kBlue).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_done ? Icons.check_circle : Icons.electric_bolt,
                      color: _done ? kGreen : kBlue),
                  const SizedBox(width: 8),
                  Text(
                    _done
                        ? '充電完成！電量已達 80%'
                        : '正在充電中... 目標 80%',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _done ? kGreen : kBlue),
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (!_done)
              OutlinedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('確認停止充電'),
                    content: const Text('將按實際用電量收費。'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('繼續充電')),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _done = true);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: kRed),
                        child: const Text('停止'),
                      ),
                    ],
                  ),
                ),
                icon: const Icon(Icons.stop_circle_outlined, color: kRed),
                label: const Text('停止充電',
                    style: TextStyle(color: kRed)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: kRed),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Payment History Screen ────────────────────────────────────────────────────

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  static const _records = [
    {'station': '台電北門充電站', 'date': '2026/03/09', 'kwh': '27.3', 'cost': '95', 'soc': '20→80%'},
    {'station': 'U-POWER 西門站', 'date': '2026/03/07', 'kwh': '18.0', 'cost': '76', 'soc': '30→60%'},
    {'station': '全家便利超充站', 'date': '2026/03/05', 'kwh': '36.0', 'cost': '137', 'soc': '10→70%'},
    {'station': 'TESLA 超充 101', 'date': '2026/03/01', 'kwh': '45.0', 'cost': '315', 'soc': '5→80%'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('付款記錄')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [kGreen, Color(0xFF1B5E20)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                _SummaryItem('本月充電', '4 次'),
                _SummaryItem('本月電量', '126.3 kWh'),
                _SummaryItem('本月費用', 'NT\$623'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _records.length,
              itemBuilder: (_, i) {
                final r = _records[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.receipt_long,
                          color: kGreen),
                    ),
                    title: Text(r['station']!,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r['date']}  ${r['soc']}',
                            style: const TextStyle(fontSize: 12)),
                        Text('${r['kwh']} kWh',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    trailing: Text('NT\$${r['cost']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: kGreen)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Profile Screen ────────────────────────────────────────────────────────────

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _adPush = true;
  bool _chargingNotify = true;
  bool _faultNotify = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('個人設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: kGreen,
                    child: const Text('王',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('王小明',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('0912-345-678',
                          style: TextStyle(color: Colors.grey)),
                      Text('Tesla Model 3 · CCS2',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: kBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('LinkedIn ✓',
                        style: TextStyle(
                            color: kBlue, fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('車輛資訊'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.electric_car, color: kGreen),
                  title: const Text('Tesla Model 3'),
                  subtitle: const Text('電池容量：75 kWh · CCS2'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SectionLabel('通知設定'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined,
                      color: kGreen),
                  title: const Text('充電完成通知'),
                  value: _chargingNotify,
                  activeColor: kGreen,
                  onChanged: (v) =>
                      setState(() => _chargingNotify = v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.local_offer_outlined,
                      color: kGreen),
                  title: const Text('AI 廣告推播'),
                  subtitle: const Text('充電中推薦附近商家優惠'),
                  value: _adPush,
                  activeColor: kGreen,
                  onChanged: (v) => setState(() => _adPush = v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.warning_amber_outlined,
                      color: kGreen),
                  title: const Text('斷電/故障通知'),
                  value: _faultNotify,
                  activeColor: kGreen,
                  onChanged: (v) =>
                      setState(() => _faultNotify = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            icon: const Icon(Icons.logout, color: kRed),
            label: const Text('登出',
                style: TextStyle(color: kRed)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              side: const BorderSide(color: kRed),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool available;
  final String label;
  const _StatusBadge({required this.available, required this.label});
  @override
  Widget build(BuildContext context) {
    final color = available ? kGreen : kOrange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 2),
      Text(label,
          style: TextStyle(
              fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    ]);
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.grey[500])),
      );
}

class _StatItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatItem(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value,
          style: TextStyle(
              fontWeight: FontWeight.w700, color: color, fontSize: 15)),
      Text(label,
          style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]);
  }
}

class _SocSlider extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final int min, max;
  final ValueChanged<int> onChanged;
  const _SocSlider({
    required this.label,
    required this.value,
    required this.color,
    this.min = 0,
    this.max = 100,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        Text('$value%',
            style: TextStyle(
                fontWeight: FontWeight.w700, color: color, fontSize: 16)),
      ]),
      SliderTheme(
        data: SliderThemeData(
            activeTrackColor: color, thumbColor: color),
        child: Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: (max - min).clamp(1, 100),
          onChanged: (v) => onChanged(v.round()),
        ),
      ),
    ]);
  }
}

class _EstItem extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _EstItem(this.icon, this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: color),
      const SizedBox(height: 4),
      Text(value,
          style: TextStyle(
              fontWeight: FontWeight.w700, color: color, fontSize: 16)),
      Text(label,
          style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]);
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      );
}

class _OrderRow extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _OrderRow(this.label, this.value, {this.highlight = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(color: Colors.grey[600])),
            Text(value,
                style: TextStyle(
                    fontWeight: highlight
                        ? FontWeight.w800
                        : FontWeight.w500,
                    fontSize: highlight ? 18 : 14,
                    color: highlight ? kGreen : Colors.black87)),
          ],
        ),
      );
}

class _MonitorStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _MonitorStat(this.icon, this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14, color: color)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ]),
      );
}

class _SummaryItem extends StatelessWidget {
  final String label, value;
  const _SummaryItem(this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]);
}
