import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/security/biometric_service.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../authentication/application/auth_providers.dart';
import '../../application/settings_providers.dart';
import '../../application/theme_mode_provider.dart';
import 'account_deletion_screen.dart';
import 'active_sessions_screen.dart';
import 'connected_devices_screen.dart';
import 'consent_management_screen.dart';
import 'data_export_screen.dart';
import 'help_support_screen.dart';
import 'language_screen.dart';
import 'privacy_screen.dart';

/// Main settings hub. Organizes everything into logical sections rather
/// than a single flat list.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final biometricLockEnabled = ref.watch(biometricLockEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          HBSectionCard(
            title: 'Account',
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: const Text('My profile'),
                  subtitle: const Text(
                    'Edit name, contact details, and medical basics',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showComingSoon(context, 'My profile'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.family_restroom_outlined),
                  title: const Text('Family permissions'),
                  subtitle: const Text(
                    'Manage who can view your shared records',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showComingSoon(context, 'Family permissions'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Delete account'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AccountDeletionScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          HBSectionCard(
            title: 'Privacy & security',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Biometric lock'),
                  subtitle: const Text(
                    'Require fingerprint/face unlock to open the app',
                  ),
                  value: biometricLockEnabled,
                  onChanged: (value) => _onBiometricToggle(context, ref, value),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy preferences'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.fact_check_outlined),
                  title: const Text('Consent management'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ConsentManagementScreen(),
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.devices_outlined),
                  title: const Text('Connected devices'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ConnectedDevicesScreen(),
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_outlined),
                  title: const Text('Active sessions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ActiveSessionsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          HBSectionCard(
            title: 'Notifications & preferences',
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notification preferences'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      _showComingSoon(context, 'Notification preferences'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Language'),
                  subtitle: Text(language.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LanguageScreen()),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Theme'),
                  trailing: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selection) =>
                        ref.read(themeModeProvider.notifier).state =
                            selection.first,
                  ),
                ),
              ],
            ),
          ),
          HBSectionCard(
            title: 'Data',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.download_outlined),
              title: const Text('Export my data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DataExportScreen()),
              ),
            ),
          ),
          HBSectionCard(
            title: 'Support',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & support'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
            onPressed: () => _onLogout(context, ref),
          ),
          const SizedBox(height: HBSpacing.xl),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is not implemented in this build yet.')),
    );
  }

  Future<void> _onBiometricToggle(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    if (!enable) {
      ref.read(biometricLockEnabledProvider.notifier).state = false;
      return;
    }
    final available = await BiometricService().isAvailable;
    if (!available) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No biometric hardware/enrollment found on this device.',
            ),
          ),
        );
      }
      return;
    }
    ref.read(biometricLockEnabledProvider.notifier).state = true;
  }

  Future<void> _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showHBConfirmDialog(
      context,
      title: 'Log out?',
      message:
          'You will need to verify your phone number again to sign back in.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(signOutProvider)();
    }
  }
}
