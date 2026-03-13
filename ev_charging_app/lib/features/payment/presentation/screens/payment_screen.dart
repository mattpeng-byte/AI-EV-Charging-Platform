import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/custom_button.dart';

enum PaymentMethod { linePay, applePay, creditCard }

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMethod _selected = PaymentMethod.linePay;
  bool _isProcessing = false;

  Future<void> _pay() async {
    setState(() => _isProcessing = true);
    try {
      switch (_selected) {
        case PaymentMethod.linePay:
          await _launchLinePay();
          break;
        case PaymentMethod.applePay:
          // Handled by Apple Pay SDK
          break;
        case PaymentMethod.creditCard:
          _showCreditCardSheet();
          break;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('付款失敗，請稍後再試')),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _launchLinePay() async {
    // LINE Pay checkout URL (replace with actual API call result)
    const url = 'linepay://payment';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showCreditCardSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: const _CreditCardForm(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('確認付款')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _OrderRow('充電站', '台電北門充電站'),
                    const Divider(),
                    _OrderRow('充電時間', '約 45 分鐘'),
                    _OrderRow('充電電量', '約 27 kWh'),
                    _OrderRow('費率', 'NT\$3.5/度'),
                    const Divider(),
                    _OrderRow(
                      '預估費用',
                      'NT\$95',
                      highlight: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('選擇付款方式',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),

            _PaymentOption(
              method: PaymentMethod.linePay,
              selected: _selected,
              icon: Icons.chat,
              label: 'LINE Pay',
              color: const Color(0xFF00B900),
              onTap: (m) => setState(() => _selected = m),
            ),
            const SizedBox(height: 8),
            _PaymentOption(
              method: PaymentMethod.applePay,
              selected: _selected,
              icon: Icons.apple,
              label: 'Apple Pay',
              color: Colors.black,
              onTap: (m) => setState(() => _selected = m),
            ),
            const SizedBox(height: 8),
            _PaymentOption(
              method: PaymentMethod.creditCard,
              selected: _selected,
              icon: Icons.credit_card,
              label: '信用卡',
              color: AppTheme.accentBlue,
              onTap: (m) => setState(() => _selected = m),
            ),

            const Spacer(),
            CustomButton(
              label: '確認付款 NT\$95',
              isLoading: _isProcessing,
              onPressed: _pay,
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '付款後即啟動充電，系統將自動結算實際用電量',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _OrderRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              fontWeight:
                  highlight ? FontWeight.w700 : FontWeight.w500,
              fontSize: highlight ? 18 : 14,
              color: highlight ? AppTheme.primaryGreen : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final PaymentMethod method;
  final PaymentMethod selected;
  final IconData icon;
  final String label;
  final Color color;
  final ValueChanged<PaymentMethod> onTap;

  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = method == selected;
    return GestureDetector(
      onTap: () => onTap(method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? color : Colors.black87,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CreditCardForm extends StatelessWidget {
  const _CreditCardForm();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('信用卡資訊',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const TextField(
          decoration: InputDecoration(labelText: '卡號'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: '到期日 (MM/YY)'),
                keyboardType: TextInputType.datetime,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: 'CVV'),
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('確認'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
