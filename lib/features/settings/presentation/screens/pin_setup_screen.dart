/// Create/change the app-lock PIN fallback (plan section 4.12, "Optional
/// PIN fallback").
///
/// A simple two-step numeric entry (enter, then confirm) rather than a
/// custom keypad widget, consistent with how the rest of the app uses
/// plain text fields for input (see `BasirahTextField`). Pops `true` once
/// a PIN has been successfully set, so the caller (Settings) can flip the
/// "App lock" switch on only after a PIN actually exists.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/basirah_button.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _firstPin;
  String? _error;
  bool _saving = false;

  static const int _minLength = 4;
  static const int _maxLength = 6;

  bool get _isConfirmStep => _firstPin != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String value = _controller.text;
    if (value.length < _minLength) {
      setState(() => _error = 'Use at least $_minLength digits.');
      return;
    }

    if (!_isConfirmStep) {
      setState(() {
        _firstPin = value;
        _error = null;
        _controller.clear();
      });
      return;
    }

    if (value != _firstPin) {
      setState(() {
        _error = 'PINs did not match. Start again.';
        _firstPin = null;
        _controller.clear();
      });
      return;
    }

    setState(() => _saving = true);
    await ref.read(appLockServiceProvider).setPin(value);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isConfirmStep ? 'Confirm your PIN' : 'Choose a PIN')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isConfirmStep
                  ? 'Enter the same PIN again to confirm.'
                  : 'This PIN unlocks Basirah when biometrics are unavailable or turned off. '
                      'Choose $_minLength-$_maxLength digits you will remember \u2014 Basirah cannot '
                      'recover it for you.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.subtitle),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _controller,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: _maxLength,
              style: AppTypography.headlineMedium.copyWith(letterSpacing: 8),
              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(counterText: ''),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: AppTypography.bodyMedium.copyWith(color: AppColors.danger)),
            ],
            const SizedBox(height: AppSpacing.lg),
            BasirahPrimaryButton(
              label: _isConfirmStep ? 'Confirm PIN' : 'Continue',
              isLoading: _saving,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
