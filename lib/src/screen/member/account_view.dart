import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/tontine_status.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/widgets/menu_widget.dart';
import 'package:tontine_v2/src/widgets/status_badge.dart';
import '../tontine/select_tontine_view.dart';
import '../../widgets/responsive_padding.dart';
import '../../utils/responsive_helper.dart';
import '../../theme/app_theme.dart';
import '../services/dto/member_dto.dart';
import '../services/dto/password_dto.dart';
import '../services/member_service.dart';
import '../../utils/dialog_utils.dart';
import 'privacy_section.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});
  static const routeName = '/account';

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstnameController;
  late TextEditingController _lastnameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final member =
        Provider.of<AuthProvider>(context, listen: false).currentUser;
    _firstnameController = TextEditingController(text: member?.firstname ?? '');
    _lastnameController = TextEditingController(text: member?.lastname ?? '');
    _emailController = TextEditingController(text: member?.email ?? '');
    _phoneController = TextEditingController(text: member?.phone ?? '');
    _countryController = TextEditingController(text: member?.country ?? '');
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final member = authProvider.currentUser;
        final isPresident =
            member?.user?.roles?.contains(Role.PRESIDENT) ?? false;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Mon compte'),
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: SingleChildScrollView(
            padding: ResponsiveHelper.getAdaptivePadding(context, all: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUserInfoSection(context, member, isPresident),
                ResponsiveSpacing(height: 16),
                _buildActiveTontineSection(context),
                ResponsiveSpacing(height: 16),
                _buildPasswordSection(context),
                ResponsiveSpacing(height: 16),
                const PrivacySection(),
                ResponsiveSpacing(height: 16),
                _buildLogoutSection(context),
              ],
            ),
          ),
          bottomNavigationBar: const MenuWidget(),
        );
      },
    );
  }

  Widget _buildUserInfoSection(
      BuildContext context, Member? member, bool isPresident) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 20.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 16.0,
      medium: 17.0,
      large: 18.0,
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: iconPadding,
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.person,
                          color: AppColors.secondary,
                          size: iconSize,
                        ),
                      ),
                      SizedBox(width: spacing),
                      Text(
                        'Informations personnelles',
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Avatar et nom
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: isPresident
                            ? AppColors.primary
                            : AppColors.secondary,
                        child: Text(
                          _getInitials(member),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${member?.firstname ?? ''} ${member?.lastname ?? ''}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isPresident
                                    ? AppColors.primary.withAlpha(20)
                                    : AppColors.secondary.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isPresident ? 'Président' : 'Membre',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isPresident
                                      ? AppColors.primary
                                      : AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Informations détaillées
                  _buildInfoRow(
                      Icons.email, 'Email', member?.email ?? 'Non renseigné'),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.phone, 'Téléphone',
                      member?.phone ?? 'Non renseigné'),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.location_on, 'Pays',
                      member?.country ?? 'Non renseigné'),
                ],
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                  onPressed: () => _showEditDialog(member),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.tertiary.withAlpha(20),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: AppColors.tertiary,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTontineSection(BuildContext context) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 20.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 16.0,
      medium: 17.0,
      large: 18.0,
    );

    return Consumer<TontineProvider>(
      builder: (context, tontineProvider, child) {
        final currentTontine = tontineProvider.currentTontine;

        return Card(
          elevation: 3,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey.shade50,
                ],
              ),
            ),
            child: Padding(
              padding: cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: iconPadding,
                        decoration: BoxDecoration(
                          color: AppColors.tertiary.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.groups,
                          color: AppColors.tertiary,
                          size: iconSize,
                        ),
                      ),
                      SizedBox(width: spacing),
                      Text(
                        'Tontine active',
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  ResponsiveSpacing(height: 16),
                  if (currentTontine != null) ...[
                    Text(
                      currentTontine.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusBadge(
                          text: currentTontine.status == TontineStatus.CLOSED
                              ? 'Clôturée'
                              : 'Active',
                          color: currentTontine.status == TontineStatus.CLOSED
                              ? AppColors.textSecondary
                              : AppColors.success,
                          icon: currentTontine.status == TontineStatus.CLOSED
                              ? Icons.archive_outlined
                              : Icons.check_circle_outline,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${currentTontine.members.length} membres',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ] else
                    Text(
                      'Aucune tontine sélectionnée',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ResponsiveSpacing(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (currentTontine != null) {
                          _showChangeTontineConfirmation(
                            context,
                            tontineProvider,
                            currentTontine,
                          );
                        } else {
                          _handleChangeTontine(context, tontineProvider);
                        }
                      },
                      icon: Icon(Icons.swap_horiz, color: AppColors.primary),
                      label: const Text('Changer de tontine'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side:
                            BorderSide(color: AppColors.primary.withAlpha(180)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChangeTontineConfirmation(
    BuildContext context,
    TontineProvider tontineProvider,
    Tontine currentTontine,
  ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.primary, size: 26),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Changer de tontine ?'),
            ),
          ],
        ),
        content: Text(
          'Vous allez quitter « ${currentTontine.title} » et choisir une autre tontine. '
          'Confirmez-vous ?',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _handleChangeTontine(context, tontineProvider);
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _handleChangeTontine(
      BuildContext context, TontineProvider tontineProvider) {
    tontineProvider.clearCurrentTontineSelection(
      eventProvider: context.read<EventProvider>(),
      loanProvider: context.read<LoanProvider>(),
      notificationProvider: context.read<NotificationProvider>(),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      SelectTontineView.routeName,
      (route) => false,
    );
  }

  Widget _buildPasswordSection(BuildContext context) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 20.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 16.0,
      medium: 17.0,
      large: 18.0,
    );
    final listTilePadding = ResponsiveHelper.getAdaptivePadding(
      context,
      horizontal: 16.0,
      vertical: 8.0,
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: Padding(
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: iconPadding,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.lock,
                      color: AppColors.primary,
                      size: iconSize,
                    ),
                  ),
                  SizedBox(width: spacing),
                  Text(
                    'Sécurité',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              ResponsiveSpacing(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withAlpha(30),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: listTilePadding,
                  leading: Icon(
                    Icons.key,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Modifier le mot de passe',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Changer votre mot de passe de connexion',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  onTap: () => _showChangePasswordDialog(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutSection(BuildContext context) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 20.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 16.0,
      medium: 17.0,
      large: 18.0,
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: Padding(
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: iconPadding,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.logout,
                      color: AppColors.error,
                      size: iconSize,
                    ),
                  ),
                  SizedBox(width: spacing),
                  Text(
                    'Déconnexion',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              ResponsiveSpacing(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.error.withAlpha(30),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: ResponsiveHelper.getAdaptivePadding(
                    context,
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  leading: Icon(
                    Icons.exit_to_app,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Se déconnecter',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Fermer votre session et retourner à l\'écran de connexion',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.error,
                    size: 16,
                  ),
                  onTap: () => _showLogoutConfirmation(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(Member? member) {
    if (member?.firstname?.isNotEmpty == true &&
        member?.lastname?.isNotEmpty == true) {
      return '${member!.firstname!.substring(0, 1)}${member.lastname!.substring(0, 1)}'
          .toUpperCase();
    }
    return '?';
  }

  void _showEditDialog(Member? member) {
    final messenger = ScaffoldMessenger.of(context);
    showAppDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Éditer les informations personnelles'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStyledTextField(
                    controller: _firstnameController,
                    labelText: 'Prénom',
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Le prénom est requis';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                    controller: _lastnameController,
                    labelText: 'Nom',
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Le nom est requis';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                    controller: _emailController,
                    labelText: 'Email',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'L\'email est requis';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value)) {
                        return 'Veuillez entrer un email valide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                    controller: _phoneController,
                    labelText: 'Téléphone',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                    controller: _countryController,
                    labelText: 'Pays',
                    icon: Icons.location_on,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => _saveProfile(
                dialogContext: dialogContext,
                messenger: messenger,
              ),
              child: const Text('Sauvegarder'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Future<void> _saveProfile({
    required BuildContext dialogContext,
    required ScaffoldMessengerState messenger,
  }) async {
    if (_formKey.currentState!.validate()) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final currentMember = authProvider.currentUser;

        final updatedMember = CreateMemberDto(
          firstname: _firstnameController.text,
          lastname: _lastnameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          country: _countryController.text,
          roles: currentMember?.user?.roles ?? [],
        );

        await MemberService().updateMemberInfo(updatedMember);

        if (!dialogContext.mounted) return;
        Navigator.of(dialogContext).pop();
        await authProvider.loadProfile();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Informations mises à jour avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (e) {
        if (!dialogContext.mounted) return;
        showAppSnackBar(
          dialogContext,
          message: 'Erreur lors de la mise à jour',
          backgroundColor: AppColors.error,
        );
      }
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Confirmation de déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              final tontineProvider =
                  Provider.of<TontineProvider>(context, listen: false);
              tontineProvider.clearCurrentTontineSelection(
                eventProvider: context.read<EventProvider>(),
                loanProvider: context.read<LoanProvider>(),
                notificationProvider: context.read<NotificationProvider>(),
              );
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    bool showCurrentPassword = false;
    bool showNewPassword = false;
    bool showConfirmPassword = false;
    final messenger = ScaffoldMessenger.of(context);

    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.lock,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Changer le mot de passe',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    // Content
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Mot de passe actuel
                              _buildPasswordField(
                                controller: currentPasswordController,
                                label: 'Mot de passe actuel',
                                hint: 'Entrez votre mot de passe actuel',
                                icon: Icons.lock_outline,
                                showPassword: showCurrentPassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    showCurrentPassword = !showCurrentPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Le mot de passe actuel est requis';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Nouveau mot de passe
                              _buildPasswordField(
                                controller: newPasswordController,
                                label: 'Nouveau mot de passe',
                                hint: 'Entrez votre nouveau mot de passe',
                                icon: Icons.lock,
                                showPassword: showNewPassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    showNewPassword = !showNewPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Le nouveau mot de passe est requis';
                                  }
                                  if (value.length < 6) {
                                    return 'Le mot de passe doit contenir au moins 6 caractères';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Confirmation du nouveau mot de passe
                              _buildPasswordField(
                                controller: confirmPasswordController,
                                label: 'Confirmer le nouveau mot de passe',
                                hint: 'Confirmez votre nouveau mot de passe',
                                icon: Icons.lock_reset,
                                showPassword: showConfirmPassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    showConfirmPassword = !showConfirmPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'La confirmation du mot de passe est requise';
                                  }
                                  if (value != newPasswordController.text) {
                                    return 'Les mots de passe ne correspondent pas';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Footer avec boutons
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Annuler'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      if (formKey.currentState!.validate()) {
                                        setState(() {
                                          isLoading = true;
                                        });

                                        try {
                                          final passwordDto = ChangePasswordDto(
                                            currentPassword:
                                                currentPasswordController.text,
                                            newPassword:
                                                newPasswordController.text,
                                            confirmPassword:
                                                confirmPasswordController.text,
                                          );

                                          await Provider.of<AuthProvider>(
                                                  context,
                                                  listen: false)
                                              .changePassword(passwordDto);

                                          if (!context.mounted) return;
                                          Navigator.pop(context);
                                          messenger.showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Mot de passe modifié avec succès'),
                                              backgroundColor:
                                                  AppColors.success,
                                            ),
                                          );
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          showAppSnackBar(
                                            context,
                                            message: 'Erreur: ${e.toString()}',
                                            backgroundColor: AppColors.error,
                                          );
                                        } finally {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        }
                                      }
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: isLoading
                                  ? const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text('Modification...'),
                                      ],
                                    )
                                  : const Text('Modifier le mot de passe'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool showPassword,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !showPassword,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primary),
            suffixIcon: IconButton(
              icon: Icon(
                showPassword ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textSecondary,
              ),
              onPressed: onToggleVisibility,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
        ),
      ],
    );
  }
}
