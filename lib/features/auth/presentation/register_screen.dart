import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../shared/widgets/gujarati_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameGuController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _villageController = TextEditingController();
  final _talukaController = TextEditingController();
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedCityId = '52220000-0000-0000-0000-000000000101'; // Surat default
  bool _submitting = false;

  static const _cities = [
    ('52220000-0000-0000-0000-000000000101', 'સુરત (Surat)'),
    ('52220000-0000-0000-0000-000000000102', 'અમદાવાદ (Ahmedabad)'),
    ('52220000-0000-0000-0000-000000000103', 'આણંદ (Anand)'),
    ('52220000-0000-0000-0000-000000000104', 'વિજાપુર (Vijapur)'),
  ];

  @override
  void dispose() {
    _nameGuController.dispose();
    _nameEnController.dispose();
    _villageController.dispose();
    _talukaController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await ref.read(apiClientProvider).dio.post(
        '/api/members/register',
        data: {
          'cityId': _selectedCityId,
          'nameGu': _nameGuController.text.trim(),
          'nameEn': _nameEnController.text.trim(),
          'villageName': _villageController.text.trim(),
          'talukaName': _talukaController.text.trim(),
          'districtName': _districtController.text.trim(),
          'address': _addressController.text.trim(),
        },
      );
      if (mounted) {
        context.go('/status');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ભૂલ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('સભ્ય નોંધણી')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GujaratiTextField(
                controller: _nameGuController,
                labelText: 'પૂરું નામ (ગુજરાતી)',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'નામ લખો' : null,
              ),
              const SizedBox(height: 12),
              GujaratiTextField(
                controller: _nameEnController,
                labelText: 'Full Name (English)',
                fieldType: TransliterationFieldType.email,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter English name' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCityId,
                decoration: const InputDecoration(labelText: 'હાલનું શહેર (City)'),
                items: _cities
                    .map((c) => DropdownMenuItem(value: c.$1, child: Text(c.$2)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCityId = v);
                },
              ),
              const SizedBox(height: 12),
              GujaratiTextField(
                controller: _villageController,
                labelText: 'મૂળ ગામ (Village)',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'ગામ લખો' : null,
              ),
              const SizedBox(height: 12),
              GujaratiTextField(
                controller: _talukaController,
                labelText: 'તાલુકો (Taluka)',
              ),
              const SizedBox(height: 12),
              GujaratiTextField(
                controller: _districtController,
                labelText: 'જિલ્લો (District)',
              ),
              const SizedBox(height: 12),
              GujaratiTextField(
                controller: _addressController,
                labelText: 'સરનામું (Address)',
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('નોંધણી સબમિટ કરો'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
