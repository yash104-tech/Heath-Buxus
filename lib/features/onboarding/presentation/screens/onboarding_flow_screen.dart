import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/services/profile_service.dart';

/// Progressive onboarding: welcome → basic details → consent, rather than
/// one long form, per the "avoid overwhelming users with long forms"
/// product direction. Three steps is enough to unblock Dashboard/My
/// Health; conditions, allergies, and habits are collected later inside
/// My Health itself, where their purpose is clearer in context.
class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  int _step = 0;
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  DateTime? _dob;
  Gender? _gender;
  bool _consentGiven = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentProfileProvider);
    _firstNameController.text = profile.firstName;
    _lastNameController.text = profile.lastName;
    _dob = profile.dateOfBirth;
    _gender = profile.gender;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(HBSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: List.generate(3, (i) {
                  final active = i <= _step;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 2 ? HBSpacing.sm : 0),
                      child: AnimatedContainer(
                        duration: HBMotion.normal,
                        curve: Curves.easeOutCubic,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? HBColors.primary
                              : Theme.of(context).colorScheme.outline,
                          borderRadius: BorderRadius.circular(HBRadius.pill),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: HBSpacing.xxl),
              Expanded(
                child: AnimatedSwitcher(
                  duration: HBMotion.normal,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(key: ValueKey(_step), child: _buildStep(context)),
                ),
              ),
              const SizedBox(height: HBSpacing.lg),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _canAdvance ? _onNext : null,
                    child: Text(_step < 2 ? 'Continue' : 'Get started'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _canAdvance {
    switch (_step) {
      case 0:
        return true;
      case 1:
        return _firstNameController.text.trim().isNotEmpty &&
            _lastNameController.text.trim().isNotEmpty;
      case 2:
        return _consentGiven;
      default:
        return false;
    }
  }

  Widget _buildStep(BuildContext context) {
    final theme = Theme.of(context);
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: HBColors.heroGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.health_and_safety_rounded, size: 44, color: Colors.white),
            ),
            const SizedBox(height: HBSpacing.xl),
            Text('Welcome to Health Buxus', style: theme.textTheme.headlineLarge),
            const SizedBox(height: HBSpacing.sm),
            Text(
              'Your complete personal health record — organized, secure, and '
              'with you wherever you go. Let\'s set up the basics first.',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        );
      case 1:
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tell us about you', style: theme.textTheme.headlineSmall),
              const SizedBox(height: HBSpacing.sm),
              Text(
                'This helps us personalize reminders and preventive-care suggestions.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: HBSpacing.xl),
              TextField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: HBSpacing.md),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  _dob == null ? 'Date of birth' : '${_dob!.day}/${_dob!.month}/${_dob!.year}',
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dob ?? DateTime(1990),
                    firstDate: DateTime(1920),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
              ),
              const SizedBox(height: HBSpacing.md),
              SegmentedButton<Gender>(
                segments: const [
                  ButtonSegment(value: Gender.male, label: Text('Male')),
                  ButtonSegment(value: Gender.female, label: Text('Female')),
                ],
                selected: _gender == null ? {} : {_gender!},
                emptySelectionAllowed: true,
                onSelectionChanged: (s) => setState(() => _gender = s.isEmpty ? null : s.first),
              ),
            ],
          ),
        );
      case 2:
      default:
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Before we continue', style: theme.textTheme.headlineSmall),
              const SizedBox(height: HBSpacing.sm),
              Text(
                'Health Buxus stores sensitive personal and medical information. '
                'We ask for your consent so you understand what is collected and why, '
                'and so family members and healthcare professionals only see what you '
                'explicitly choose to share with them.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: HBSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(HBRadius.md),
                ),
                child: CheckboxListTile(
                  value: _consentGiven,
                  onChanged: (v) => setState(() => _consentGiven = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(HBRadius.md),
                  ),
                  title: const Text(
                    'I consent to Health Buxus storing and processing my health '
                    'information as described in the Privacy Policy.',
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  void _onNext() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }

    ref
        .read(currentProfileProvider.notifier)
        .update(
          (p) => p.copyWith(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            dateOfBirth: _dob,
            gender: _gender,
          ),
        );
    ref.read(onboardingCompleteProvider.notifier).state = true;
    context.go('/home');
  }
}
