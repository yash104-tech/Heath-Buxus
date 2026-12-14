import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';
import '../../application/auth_providers.dart';
import '../../domain/auth_models.dart';

const _dialCodes = [
  (dial: '+91', country: 'IN'),
  (dial: '+1', country: 'US'),
  (dial: '+44', country: 'GB'),
  (dial: '+971', country: 'AE'),
  (dial: '+65', country: 'SG'),
];

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  AuthenticationType _type = AuthenticationType.twoFactor;
  String _dialCode = '+91';
  bool _rememberDevice = true;
  String? _verifyError;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signInState = ref.watch(signInControllerProvider);
    final challenge = signInState.valueOrNull;
    final isLoading = signInState.isLoading;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: HBColors.heroGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(HBSpacing.xl, HBSpacing.lg, HBSpacing.xl, HBSpacing.xl),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(HBRadius.sm),
                      ),
                      child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: HBSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Health Buxus',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: HBMotion.fast,
                            child: Text(
                              challenge != null
                                  ? 'Enter the code sent to you'
                                  : 'Sign in to your health record',
                              key: ValueKey(challenge != null),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(HBRadius.xl)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          HBSpacing.xl,
                          HBSpacing.xxl,
                          HBSpacing.xl,
                          HBSpacing.xl,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: HBMotion.normal,
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.05, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                              child: challenge == null
                                  ? _PhoneStep(
                                      key: const ValueKey('phone-step'),
                                      phoneController: _phoneController,
                                      emailController: _emailController,
                                      type: _type,
                                      dialCode: _dialCode,
                                      rememberDevice: _rememberDevice,
                                      isLoading: isLoading,
                                      onTypeChanged: (t) => setState(() => _type = t),
                                      onDialCodeChanged: (d) => setState(() => _dialCode = d),
                                      onRememberChanged: (v) => setState(() => _rememberDevice = v),
                                      onSend: _onSend,
                                    )
                                  : _OtpStep(
                                      key: const ValueKey('otp-step'),
                                      challenge: challenge,
                                      isLoading: isLoading,
                                      error: _verifyError,
                                      onVerify: _onVerify,
                                      onResend: _onSend,
                                      onUseDifferentNumber: () =>
                                          ref.read(signInControllerProvider.notifier).reset(),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSend() async {
    await ref
        .read(signInControllerProvider.notifier)
        .requestOtp(
          phoneNo: '$_dialCode ${_phoneController.text.trim()}',
          email: _type == AuthenticationType.twoFactor ? _emailController.text.trim() : null,
          type: _type,
        );
  }

  Future<void> _onVerify(String phoneOtp, String emailOtp) async {
    setState(() => _verifyError = null);
    final ok = await ref
        .read(signInControllerProvider.notifier)
        .verifyAndSignIn(phoneOtp: phoneOtp, emailOtp: emailOtp);
    if (!ok && mounted) {
      setState(() => _verifyError = 'Incorrect code. Please try again.');
    }
  }
}

void _showPrivacyDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Privacy & Terms'),
      content: const Text(
        'Health Buxus encrypts your health data in transit and at rest. '
        'This demo build uses locally-simulated authentication only — no '
        'data leaves this device. See the full Health Buxus HLD for the '
        'production security model.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    ),
  );
}

class _PhoneStep extends StatelessWidget {
  const _PhoneStep({
    super.key,
    required this.phoneController,
    required this.emailController,
    required this.type,
    required this.dialCode,
    required this.rememberDevice,
    required this.isLoading,
    required this.onTypeChanged,
    required this.onDialCodeChanged,
    required this.onRememberChanged,
    required this.onSend,
  });

  final TextEditingController phoneController;
  final TextEditingController emailController;
  final AuthenticationType type;
  final String dialCode;
  final bool rememberDevice;
  final bool isLoading;
  final ValueChanged<AuthenticationType> onTypeChanged;
  final ValueChanged<String> onDialCodeChanged;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Welcome back', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: HBSpacing.xs),
        Text(
          "We'll text you a one-time code — no password needed.",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: HBSpacing.xl),
        SegmentedButton<AuthenticationType>(
          segments: const [
            ButtonSegment(value: AuthenticationType.twoFactor, label: Text('Phone + Email')),
            ButtonSegment(value: AuthenticationType.singleFactor, label: Text('Phone only')),
          ],
          selected: {type},
          onSelectionChanged: (s) => onTypeChanged(s.first),
        ),
        const SizedBox(height: HBSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: HBSpacing.sm),
              decoration: BoxDecoration(
                color: HBColors.surfaceAlt,
                borderRadius: BorderRadius.circular(HBRadius.md),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: dialCode,
                  borderRadius: BorderRadius.circular(HBRadius.md),
                  items: [
                    for (final c in _dialCodes)
                      DropdownMenuItem(value: c.dial, child: Text('${c.country} ${c.dial}')),
                  ],
                  onChanged: (v) {
                    if (v != null) onDialCodeChanged(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: HBSpacing.sm),
            Expanded(
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile no.',
                  prefixIcon: Icon(Icons.phone_iphone_rounded),
                ),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: HBMotion.fast,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: type == AuthenticationType.twoFactor
              ? Padding(
                  padding: const EdgeInsets.only(top: HBSpacing.md),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: HBSpacing.md),
        InkWell(
          borderRadius: BorderRadius.circular(HBRadius.sm),
          onTap: () => onRememberChanged(!rememberDevice),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HBSpacing.xs),
            child: Row(
              children: [
                SizedBox(
                  height: 22,
                  width: 22,
                  child: Checkbox(
                    value: rememberDevice,
                    onChanged: (v) => onRememberChanged(v ?? true),
                  ),
                ),
                const SizedBox(width: HBSpacing.sm),
                Expanded(
                  child: Text(
                    'Keep this device trusted for 30 days',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HBSpacing.lg),
        FilledButton(
          onPressed: isLoading ? null : onSend,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Send verification code'),
                    SizedBox(width: HBSpacing.sm),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
        ),
        const SizedBox(height: HBSpacing.lg),
        Container(height: 1, color: HBColors.surfaceBorder),
        const SizedBox(height: HBSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.verified_user_rounded, size: 16, color: HBColors.primary),
                  const SizedBox(width: HBSpacing.xs),
                  Expanded(
                    child: Text(
                      'Your health data is encrypted and private',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _showPrivacyDialog(context),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
              child: const Text('Privacy & Terms'),
            ),
          ],
        ),
      ],
    );
  }
}

class _OtpStep extends StatefulWidget {
  const _OtpStep({
    super.key,
    required this.challenge,
    required this.isLoading,
    required this.error,
    required this.onVerify,
    required this.onResend,
    required this.onUseDifferentNumber,
  });

  final AuthenticationChallenge challenge;
  final bool isLoading;
  final String? error;
  final Future<void> Function(String phoneOtp, String emailOtp) onVerify;
  final VoidCallback onResend;
  final VoidCallback onUseDifferentNumber;

  @override
  State<_OtpStep> createState() => _OtpStepState();
}

class _OtpStepState extends State<_OtpStep> {
  final _phoneDigits = List.generate(6, (_) => TextEditingController());
  final _phoneFocus = List.generate(6, (_) => FocusNode());
  final _emailDigits = List.generate(6, (_) => TextEditingController());
  final _emailFocus = List.generate(6, (_) => FocusNode());
  Timer? _timer;
  int _resendSeconds = 30;

  bool get _isTwoFactor => widget.challenge.type == AuthenticationType.twoFactor;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void didUpdateWidget(covariant _OtpStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.token != widget.challenge.token) {
      for (final c in _phoneDigits) {
        c.clear();
      }
      for (final c in _emailDigits) {
        c.clear();
      }
      _startResendTimer();
    }
  }

  void _startResendTimer() {
    _timer?.cancel();
    _resendSeconds = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _resendSeconds = _resendSeconds > 0 ? _resendSeconds - 1 : 0);
      if (_resendSeconds == 0) timer.cancel();
    });
  }

  void _autoFillPreview() {
    final phone = widget.challenge.previewPhoneOtp;
    final email = widget.challenge.previewEmailOtp;
    if (phone != null) {
      for (var i = 0; i < 6 && i < phone.length; i++) {
        _phoneDigits[i].text = phone[i];
      }
    }
    if (_isTwoFactor && email != null) {
      for (var i = 0; i < 6 && i < email.length; i++) {
        _emailDigits[i].text = email[i];
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _phoneDigits) {
      c.dispose();
    }
    for (final f in _phoneFocus) {
      f.dispose();
    }
    for (final c in _emailDigits) {
      c.dispose();
    }
    for (final f in _emailFocus) {
      f.dispose();
    }
    super.dispose();
  }

  String _joined(List<TextEditingController> controllers) =>
      controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    final hasPreview =
        widget.challenge.previewPhoneOtp != null || widget.challenge.previewEmailOtp != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Step 2 of 3 · Verify identity',
                style: HBTypography.caption.copyWith(color: HBColors.textSecondary),
              ),
            ),
            TextButton.icon(
              onPressed: widget.isLoading ? null : widget.onUseDifferentNumber,
              icon: const Icon(Icons.arrow_back_rounded, size: 14),
              label: const Text('Change number'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
            ),
          ],
        ),
        const SizedBox(height: HBSpacing.md),
        Text('Verify your number', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: HBSpacing.xs),
        Text(
          'Enter the 6-digit code sent to your phone'
          '${_isTwoFactor ? ' and email' : ''}.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: HBSpacing.xl),
        Text('Phone verification code', style: HBTypography.labelMedium.copyWith(color: HBColors.textPrimary)),
        const SizedBox(height: HBSpacing.sm),
        _OtpBoxRow(controllers: _phoneDigits, focusNodes: _phoneFocus, hasError: widget.error != null),
        if (_isTwoFactor) ...[
          const SizedBox(height: HBSpacing.lg),
          Text('Email verification code', style: HBTypography.labelMedium.copyWith(color: HBColors.textPrimary)),
          const SizedBox(height: HBSpacing.sm),
          _OtpBoxRow(controllers: _emailDigits, focusNodes: _emailFocus, hasError: widget.error != null),
        ],
        if (hasPreview) ...[
          const SizedBox(height: HBSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: HBSpacing.md, vertical: HBSpacing.sm),
            decoration: BoxDecoration(
              color: HBColors.surfaceAlt,
              borderRadius: BorderRadius.circular(HBRadius.md),
              border: Border.all(color: HBColors.surfaceBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.science_outlined, size: 16, color: HBColors.primary),
                const SizedBox(width: HBSpacing.sm),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: HBTypography.caption.copyWith(color: HBColors.textSecondary),
                      children: [
                        const TextSpan(text: 'Preview OTP: '),
                        TextSpan(
                          text: [
                            widget.challenge.previewPhoneOtp,
                            if (_isTwoFactor) widget.challenge.previewEmailOtp,
                          ].whereType<String>().join('  ·  '),
                          style: HBTypography.labelMedium.copyWith(
                            color: HBColors.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _autoFillPreview,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                  child: const Text('Auto-fill'),
                ),
              ],
            ),
          ),
        ],
        AnimatedSize(
          duration: HBMotion.fast,
          alignment: Alignment.topCenter,
          child: widget.error == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: HBSpacing.md),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: HBSpacing.xs),
                      Expanded(
                        child: Text(widget.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: HBSpacing.xl),
        FilledButton(
          onPressed: widget.isLoading
              ? null
              : () => widget.onVerify(_joined(_phoneDigits), _isTwoFactor ? _joined(_emailDigits) : ''),
          child: widget.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Verify & sign in'),
        ),
        const SizedBox(height: HBSpacing.md),
        Center(
          child: _resendSeconds > 0
              ? Text(
                  'Resend code in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                  style: HBTypography.caption.copyWith(color: HBColors.textSecondary),
                )
              : TextButton(
                  onPressed: widget.isLoading
                      ? null
                      : () {
                          widget.onResend();
                          _startResendTimer();
                        },
                  child: const Text('Resend code'),
                ),
        ),
      ],
    );
  }
}

class _OtpBoxRow extends StatelessWidget {
  const _OtpBoxRow({
    required this.controllers,
    required this.focusNodes,
    required this.hasError,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < controllers.length; i++) ...[
          if (i > 0) const SizedBox(width: HBSpacing.sm),
          Expanded(
            child: AnimatedBuilder(
              animation: controllers[i],
              builder: (context, _) {
                final filled = controllers[i].text.isNotEmpty;
                return Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: hasError ? HBColors.coral50 : (filled ? HBColors.surface : HBColors.surfaceAlt),
                    borderRadius: BorderRadius.circular(HBRadius.md),
                    border: Border.all(
                      color: hasError
                          ? HBColors.danger
                          : (filled ? HBColors.primary : HBColors.surfaceBorder),
                      width: filled || hasError ? 1.5 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: controllers[i],
                    focusNode: focusNodes[i],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: HBTypography.headlineSmall.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) {
                      if (value.isNotEmpty && i < controllers.length - 1) {
                        focusNodes[i + 1].requestFocus();
                      } else if (value.isEmpty && i > 0) {
                        focusNodes[i - 1].requestFocus();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
