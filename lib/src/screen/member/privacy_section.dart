import '../../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/feature_flags.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/loan_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/legal_links.dart';
import '../login_view.dart';
import '../services/member_service.dart';

/// Politique de confidentialité et suppression du compte.
class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.privacy_tip_outlined,
              color: AppColors.primary,
            ),
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => LegalLinks.openPrivacyPolicy(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: AppColors.error,
            ),
            title: Text(
              l10n.deleteMyAccount,
              style: TextStyle(color: AppColors.error),
            ),
            onTap: () => _confirmDeletion(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeletion(BuildContext context) async {
    // Récupérés avant l'attente : l'écran est remplacé après la suppression.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final tontineProvider = context.read<TontineProvider>();
    final eventProvider = context.read<EventProvider>();
    final loanProvider = context.read<LoanProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (deleted != true) return;

    tontineProvider.clearCurrentTontineSelection(
      eventProvider: eventProvider,
      loanProvider: loanProvider,
      notificationProvider: notificationProvider,
    );
    navigator.pushNamedAndRemoveUntil(LoginView.routeName, (_) => false);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.yourAccountHasBeenDeleted)),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_passwordController.text.isEmpty) {
      setState(() => _error = l10n.enterYourPassword);
      return;
    }
    setState(() {
      _isDeleting = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().deleteAccount(_passwordController.text);
      if (mounted) Navigator.of(context).pop(true);
    } on WrongPasswordException {
      _showError(l10n.wrongPassword);
    } catch (_) {
      _showError(l10n.unableToDeleteTryAgainLater);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _isDeleting = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: AlertDialog(
        title: Text(l10n.deleteMyAccount2),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.thisActionIsPermanentYourNameContact(kLoansEnabled ? l10n.yourContributionsAndLoans : l10n.yourContributionsAndTheOtherAmountsAlready),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                enabled: !_isDeleting,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  errorText: _error,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed:
                _isDeleting ? null : () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _isDeleting ? null : _delete,
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(_isDeleting ? l10n.deleting : l10n.deleteLabel),
          ),
        ],
      ),
    );
  }
}
