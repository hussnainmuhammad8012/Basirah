/// App lock screen (plan sections 4.12 and 7.9, task "Add app lock
/// flow"). Shown at [RouteNames.lock] on cold start (when app lock is
/// enabled) and whenever the app resumes from the background after the
/// configured auto-lock duration has elapsed (see `app/basirah_app.dart`).
///
/// Tries biometric unlock automatically (if enabled and available), and
/// always offers the PIN fallback. If lock is somehow enabled with no PIN
/// configured yet (should not normally happen — Settings requires setting
/// a PIN before turning lock on — but this avoids ever locking the user
/// out of their own local data), it sends the user to set one up first.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final TextEditingController _pinController = TextEditingController();

  bool _loading = true;
  bool _hasPin = false;
  bool _canUseBiometrics = false;
  bool _checkingBiometrics = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final service = ref.read(appLockServiceProvider);
    final bool hasPin = await service.hasPin();
    final bool biometricEnabled = await service.isBiometricUnlockEnabled();
    final bool canCheck = biometricEnabled && await service.canCheckBiometrics();

    if (!mounted) {
      return;
    }
    setState(() {
      _hasPin = hasPin;
      _canUseBiometrics = canCheck;
      _loading = false;
    });

    if (!hasPin) {
      final bool? created = await context.push<bool>(RouteNames.pinSetup);
      if (created == true && mounted) {
        setState(() => _hasPin = true);
        _unlock();
      }
      return;
    }

    if (canCheck) {
      await _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    setState(() => _checkingBiometrics = true);
    final bool ok =
        await ref.read(appLockServiceProvider).authenticate(reason: 'Unlock Basirah');
    if (!mounted) {
      return;
    }
    setState(() => _checkingBiometrics = false);
    if (ok) {
      _unlock();
    }
  }

  Future<void> _verifyPin() async {
    final bool ok = await ref.read(appLockServiceProvider).verifyPin(_pinController.text);
    if (!mounted) {
      return;
    }
    if (ok) {
      _unlock();
    } else {
      setState(() {
        _error = 'Incorrect PIN.';
        _pinController.clear();
      });
    }
  }

  void _unlock() {
    if (mounted) {
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Image.asset(
                      'assets/images/logo.png',
                      width: 96,
                      height: 96,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Basirah is locked',
                      style: AppTypography.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your data stays private on this device.',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (_hasPin) ...<Widget>[
                      TextField(
                        controller: _pinController,
                        autofocus: !_canUseBiometrics,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 6,
                        style: AppTypography.headlineMedium.copyWith(letterSpacing: 8),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'PIN', counterText: ''),
                        onSubmitted: (_) => _verifyPin(),
                      ),
                      if (_error != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _error!,
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.danger),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      BasirahPrimaryButton(label: 'Unlock', onPressed: _verifyPin),
                    ],
                    if (_canUseBiometrics) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      BasirahSecondaryButton(
                        label: _checkingBiometrics ? 'Checking\u2026' : 'Use biometrics',
                        icon: Icons.fingerprint,
                        onPressed: _checkingBiometrics ? null : _tryBiometric,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
