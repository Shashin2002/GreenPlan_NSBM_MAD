import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SettingsChangePasswordDialog extends StatefulWidget {
  const SettingsChangePasswordDialog({
    required this.user,
    required this.authGateway,
    super.key,
  });

  final User? user;
  final LoginAuthGateway authGateway;

  @override
  State<SettingsChangePasswordDialog> createState() =>
      _SettingsChangePasswordDialogState();
}

class _SettingsChangePasswordDialogState
    extends State<SettingsChangePasswordDialog> {
  var _sending = false;
  String? _error;

  bool get _hasEmailPasswordProvider =>
      widget.user?.providerData.any(
        (provider) => provider.providerId == 'password',
      ) ??
      false;

  bool get _canSend =>
      (widget.user?.emailVerified ?? false) &&
      (widget.user?.email?.trim().isNotEmpty ?? false) &&
      _hasEmailPasswordProvider;

  String _restrictionMessage(AppLocalizations l10n) {
    if (widget.user?.email?.trim().isEmpty ?? true) {
      return l10n.text('passwordResetIdentityUnavailable');
    }
    if (!_hasEmailPasswordProvider) {
      return l10n.text('passwordResetProviderUnsupported');
    }
    if (widget.user?.emailVerified != true) {
      return l10n.text('passwordResetEmailNotVerified');
    }
    return l10n.text('settingsPasswordResetPrompt');
  }

  Future<void> _send() async {
    if (_sending || !_canSend) return;
    final email = widget.user!.email!.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.authGateway.sendPasswordResetEmail(email);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final successMessage =
          AppLocalizations.of(context).text('resetEmailRequested');
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _errorFor(error.code));
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              AppLocalizations.of(context).text('unableToSendResetEmail'),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _errorFor(String code) {
    final l10n = AppLocalizations.of(context);
    switch (code) {
      case 'too-many-requests':
        return l10n.text('tooManyAttempts');
      case 'network-request-failed':
        return l10n.text('resetNetworkError');
      default:
        return l10n.text('unableToSendResetEmail');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final email = widget.user?.email?.trim();
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.text('changePassword')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_restrictionMessage(l10n)),
          if (_canSend && email != null) ...[
            const SizedBox(height: 12),
            SelectableText(email),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        if (_canSend)
          FilledButton(
            onPressed: _sending ? null : _send,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
            ),
            child: _sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.text('sendEmail')),
          ),
      ],
    );
  }
}
