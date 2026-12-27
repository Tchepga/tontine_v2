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
            title: const Text('Politique de confidentialité'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => LegalLinks.openPrivacyPolicy(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: AppColors.error,
            ),
            title: const Text(
              'Supprimer mon compte',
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
      const SnackBar(content: Text('Votre compte a été supprimé.')),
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
      setState(() => _error = 'Saisissez votre mot de passe');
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
      _showError('Mot de passe incorrect');
    } catch (_) {
      _showError('Suppression impossible. Réessayez plus tard.');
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
        title: const Text('Supprimer mon compte ?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cette action est définitive. Votre nom, vos coordonnées et '
                'votre accès seront effacés.\n\n'
                '${kLoansEnabled ? 'Vos cotisations et vos prêts' : 'Vos cotisations et les autres montants déjà enregistrés'} '
                'resteront dans les comptes de la tontine sous le nom '
                '« Ancien membre ».\n\n'
                'Si vous êtes le seul président, la présidence passera à un '
                'autre membre du bureau, ou à défaut au plus ancien membre.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                enabled: !_isDeleting,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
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
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: _isDeleting ? null : _delete,
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(_isDeleting ? 'Suppression…' : 'Supprimer'),
          ),
        ],
      ),
    );
  }
}
