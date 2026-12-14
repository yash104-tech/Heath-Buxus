import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/personal_health_providers.dart';
import '../../domain/vitals_models.dart';

/// Add-vitals form. Every field is optional — a user may log just one
/// or two values on a given day, per the product direction of not
/// overwhelming the user with mandatory fields.
class AddVitalsScreen extends ConsumerStatefulWidget {
  const AddVitalsScreen({super.key});

  @override
  ConsumerState<AddVitalsScreen> createState() => _AddVitalsScreenState();
}

class _AddVitalsScreenState extends ConsumerState<AddVitalsScreen> {
  DateTime _recordedAt = DateTime.now();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _systolic = TextEditingController();
  final _diastolic = TextEditingController();
  final _pulse = TextEditingController();
  final _spo2 = TextEditingController();
  final _temperature = TextEditingController();
  final _fastingSugar = TextEditingController();
  final _ppbs = TextEditingController();
  final _grbs = TextEditingController();
  final _hba1c = TextEditingController();
  final _eyesight = TextEditingController();
  bool? _isDiabetic;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _height,
      _weight,
      _systolic,
      _diastolic,
      _pulse,
      _spo2,
      _temperature,
      _fastingSugar,
      _ppbs,
      _grbs,
      _hba1c,
      _eyesight,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log vitals'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              '${_recordedAt.day}/${_recordedAt.month}/${_recordedAt.year}',
            ),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _recordedAt,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _recordedAt = picked);
            },
          ),
          const SizedBox(height: HBSpacing.lg),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _height,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Height (cm)'),
                ),
              ),
              const SizedBox(width: HBSpacing.md),
              Expanded(
                child: TextField(
                  controller: _weight,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: HBSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _systolic,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Systolic (mmHg)',
                  ),
                ),
              ),
              const SizedBox(width: HBSpacing.md),
              Expanded(
                child: TextField(
                  controller: _diastolic,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Diastolic (mmHg)',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _pulse,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pulse rate (bpm)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _spo2,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'SpO2 (%)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _temperature,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Temperature (°C)'),
          ),
          const SizedBox(height: HBSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Diabetic'),
            value: _isDiabetic ?? false,
            onChanged: (v) => setState(() => _isDiabetic = v),
          ),
          TextField(
            controller: _fastingSugar,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Fasting sugar (mg/dL)',
            ),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _ppbs,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'PPBS (mg/dL)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _grbs,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'GRBS (mg/dL)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _hba1c,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'HbA1c (%)'),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _eyesight,
            decoration: const InputDecoration(labelText: 'Eyesight'),
          ),
        ],
      ),
    );
  }

  double? _d(TextEditingController c) => double.tryParse(c.text.trim());
  int? _i(TextEditingController c) => int.tryParse(c.text.trim());

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(vitalsControllerProvider.notifier)
        .add(
          VitalsEntry(
            id: '',
            recordedAt: _recordedAt,
            heightCm: _d(_height),
            weightKg: _d(_weight),
            systolic: _i(_systolic),
            diastolic: _i(_diastolic),
            pulseRateBpm: _i(_pulse),
            spo2Percent: _i(_spo2),
            temperatureC: _d(_temperature),
            isDiabetic: _isDiabetic,
            fastingSugarMgDl: _d(_fastingSugar),
            ppbsMgDl: _d(_ppbs),
            grbsMgDl: _d(_grbs),
            hba1cPercent: _d(_hba1c),
            eyesight: _eyesight.text.trim().isEmpty
                ? null
                : _eyesight.text.trim(),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }
}
