import 'package:flutter/material.dart';

import '../../../../app/theme/spacing_tokens.dart';

/// Demo data-export flow. No real export file is generated — this app
/// has no backend/local database wired up yet to export from.
class DataExportScreen extends StatefulWidget {
  const DataExportScreen({super.key});

  @override
  State<DataExportScreen> createState() => _DataExportScreenState();
}

class _DataExportScreenState extends State<DataExportScreen> {
  bool _preparing = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export my data')),
      body: Padding(
        padding: const EdgeInsets.all(HBSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You can request a copy of the information stored in your Health '
              'Buxus account.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: HBSpacing.xl),
            if (!_done)
              ElevatedButton(
                onPressed: _preparing ? null : _requestExport,
                child: _preparing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Request export'),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  child: Text(
                    '[DEMO] Export request noted. No real file was generated — this '
                    'build has no backend or local database to export data from yet.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestExport() async {
    setState(() => _preparing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _preparing = false;
      _done = true;
    });
  }
}
