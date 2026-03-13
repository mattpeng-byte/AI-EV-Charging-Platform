import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _carModelController = TextEditingController();
  final _batteryCapacityController = TextEditingController();
  bool _isLoading = false;
  String _selectedConnector = 'CCS2';

  final List<String> _connectorTypes = ['CCS2', 'Type 2', 'CHAdeMO'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _carModelController.dispose();
    _batteryCapacityController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).register(
            name: _nameController.text,
            phone: _phoneController.text,
            carModel: _carModelController.text,
            batteryCapacityKwh:
                double.tryParse(_batteryCapacityController.text) ?? 50.0,
            connectorType: _selectedConnector,
          );
      if (mounted) context.go('/map');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('註冊失敗，請稍後再試')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('建立帳號')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionLabel('基本資料'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '姓名',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => v?.isEmpty == true ? '請輸入姓名' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '手機號碼',
                  prefixIcon: Icon(Icons.phone_android),
                ),
                validator: (v) =>
                    v == null || v.length < 10 ? '請輸入有效手機號碼' : null,
              ),
              const SizedBox(height: 24),
              _SectionLabel('車輛資訊'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _carModelController,
                decoration: const InputDecoration(
                  labelText: '車款（如 Tesla Model 3）',
                  prefixIcon: Icon(Icons.electric_car),
                ),
                validator: (v) => v?.isEmpty == true ? '請輸入車款' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _batteryCapacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '電池容量 (kWh)',
                  prefixIcon: Icon(Icons.battery_full),
                  suffixText: 'kWh',
                ),
                validator: (v) {
                  final val = double.tryParse(v ?? '');
                  if (val == null || val <= 0) return '請輸入有效電池容量';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedConnector,
                decoration: const InputDecoration(
                  labelText: '充電槍類型',
                  prefixIcon: Icon(Icons.power),
                ),
                items: _connectorTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedConnector = v!),
              ),
              const SizedBox(height: 32),
              CustomButton(
                label: '完成註冊',
                isLoading: _isLoading,
                onPressed: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }
}
