import 'package:flutter/material.dart';

import '../../../../app/theme/spacing_tokens.dart';

class _FaqEntry {
  const _FaqEntry(this.question, this.answer);
  final String question;
  final String answer;
}

const _faqs = [
  _FaqEntry(
    'Is my health data shared with anyone?',
    'No. In this build, your data stays on this device only. Any sync or '
        'cloud-storage features shown are demo UI, not a live connection to a server.',
  ),
  _FaqEntry(
    'Does the AI Assistant give medical advice?',
    'No. It can explain terms and general health information, but it does not '
        'diagnose conditions or change medications. For anything urgent, contact a '
        'doctor or emergency services directly.',
  ),
  _FaqEntry(
    'How do I remove a family member?',
    'Go to Family, select the member, and choose Delink. Delinking removes their '
        'access but keeps their historical records intact rather than deleting them.',
  ),
  _FaqEntry(
    'Can I cancel my subscription?',
    'Yes, from Settings > Subscription. Downgrading to Free removes Cloud-only '
        'features such as OCR, cross-device sync, and extra family slots.',
  ),
];

/// Demo FAQ + contact content. No live support ticketing is wired up yet.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Text(
            'Frequently asked questions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: HBSpacing.sm),
          ..._faqs.map(
            (faq) => Card(
              margin: const EdgeInsets.only(bottom: HBSpacing.sm),
              child: ExpansionTile(
                title: Text(faq.question),
                childrenPadding: const EdgeInsets.fromLTRB(
                  HBSpacing.lg,
                  0,
                  HBSpacing.lg,
                  HBSpacing.lg,
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(faq.answer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          Card(
            child: ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Contact support'),
              subtitle: const Text(
                'support@healthbuxus.example (demo address — not monitored in this build)',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
