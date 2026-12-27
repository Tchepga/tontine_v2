import '../../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_helper.dart';
import '../../utils/username_helper.dart';
import '../login_view.dart';
import '../../utils/legal_links.dart';
import '../services/dto/member_dto.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class RegisterView extends StatefulWidget {
  static const routeName = '/register';
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController(text: '');
  final _confirmPasswordController = TextEditingController(text: '');
  final _firstnameController = TextEditingController(text: '');
  final _lastnameController = TextEditingController(text: '');
  final _emailController = TextEditingController(text: '');
  final _phoneController = TextEditingController(text: '');
  String _selectedCountry = 'FR';
  String _completePhoneNumber = '';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _usernamePreview = '';
  Logger logger = Logger('RegisterView');

  @override
  void initState() {
    super.initState();
    _firstnameController.addListener(_updateUsernamePreview);
    _lastnameController.addListener(_updateUsernamePreview);
  }

  void _updateUsernamePreview() {
    setState(() {
      _usernamePreview = UsernameHelper.buildPreview(
        _firstnameController.text,
        _lastnameController.text,
      );
    });
  }

  // Liste des pays avec leurs codes ISO
  Map<String, String> get _countries => {
    'FR': l10n.france,
    'BE': l10n.belgium,
    'CH': l10n.switzerland,
    'CA': l10n.canada,
    'US': l10n.unitedStates,
    'GB': l10n.unitedKingdom,
    'DE': l10n.germany,
    'ES': l10n.spain,
    'IT': l10n.italy,
    'PT': l10n.portugal,
    'NL': l10n.netherlands,
    'SN': l10n.senegal,
    'CI': l10n.ivoryCoast,
    'CM': l10n.cameroon,
    'MG': l10n.madagascar,
    'ML': l10n.mali,
    'BF': l10n.burkinaFaso,
    'BJ': l10n.benin,
    'TG': l10n.togo,
    'GN': l10n.guinea,
    'NE': l10n.niger,
    'TD': l10n.chad,
    'CF': l10n.centralAfricanRepublic,
    'CG': l10n.congo,
    'CD': l10n.drCongo,
    'GA': l10n.gabon,
    'MR': l10n.mauritania,
    'DZ': l10n.algeria,
    'MA': l10n.morocco,
    'TN': l10n.tunisia,
    'EG': l10n.egypt,
    'ET': l10n.ethiopia,
    'KE': l10n.kenya,
    'NG': l10n.nigeria,
    'ZA': l10n.southAfrica,
    'GH': l10n.ghana,
    'AO': l10n.angola,
    'MZ': l10n.mozambique,
    'ZW': l10n.zimbabwe,
    'TZ': l10n.tanzania,
    'UG': l10n.uganda,
    'RW': l10n.rwanda,
    'BI': l10n.burundi,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Largeur maximale adaptative selon la taille de l'écran
    final maxWidth = ResponsiveHelper.getAdaptiveValue(
      context,
      small: double.infinity, // Pas de limite sur mobile
      medium: 600.0, // Limite à 600px sur tablette
      large: 500.0, // Limite à 500px sur desktop
    );

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  const SizedBox(height: 20),
                  // Logo de l'application
                  Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(10),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/calebasse2.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    l10n.createAnAccount,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.joinOurCommunityOfTontines,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  _buildTextField(
                    controller: _firstnameController,
                    label: l10n.firstName,
                    icon: Icons.badge_outlined,
                    colorScheme: colorScheme,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.thisFieldIsRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _lastnameController,
                    label: l10n.lastName,
                    icon: Icons.badge_outlined,
                    colorScheme: colorScheme,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.thisFieldIsRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildLoginInfoCard(theme, colorScheme),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _emailController,
                    label: l10n.emailRecommended,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    colorScheme: colorScheme,
                    validator: (value) {
                      final RegExp emailRegExp = RegExp(
                        r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,6}$',
                      );
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !emailRegExp.hasMatch(value.trim())) {
                        return l10n.invalidEmail;
                      }
                      return null;
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.ifYourEmailIsValidYouWill,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                      color: colorScheme.surface,
                    ),
                    child: IntlPhoneField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: l10n.phone,
                        prefixIcon: Icon(Icons.phone_outlined,
                            color: colorScheme.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        labelStyle: TextStyle(
                            color: AppColors.textSecondary),
                      ),
                      initialCountryCode: 'FR',
                      onChanged: (phone) {
                        _completePhoneNumber = phone.completeNumber;
                      },
                      validator: (value) {
                        if (value == null || value.number.isEmpty) {
                          return l10n.thisFieldIsRequired;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildCountryDropdown(colorScheme),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withAlpha(30),
                          AppColors.primary.withAlpha(15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.security, color: colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              l10n.security,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(
                          controller: _passwordController,
                          label: l10n.password,
                          icon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          colorScheme: colorScheme,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              if (!mounted) return;
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.thisFieldIsRequired;
                            }
                            if (value.length < 8) {
                              return l10n.atLeast8CharactersRequired;
                            }
                            return null;
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 4, top: 6),
                          child: Text(
                            l10n.thePasswordMustContainAtLeast8,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(
                          controller: _confirmPasswordController,
                          label: l10n.confirmThePassword,
                          icon: Icons.lock_outline,
                          obscureText: _obscureConfirmPassword,
                          colorScheme: colorScheme,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              if (!mounted) return;
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.thisFieldIsRequired;
                            }
                            if (value != _passwordController.text) {
                              return l10n.thePasswordsDoNotMatch;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _isLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: colorScheme.primary,
                          ),
                        )
                      : Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primary.withAlpha(80)
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(30),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: FilledButton(
                            onPressed: _isLoading ? null : _handleRegister,
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              shadowColor: Colors.transparent,
                              foregroundColor: colorScheme.onPrimary,
                              disabledBackgroundColor: AppColors.textLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              l10n.signUp,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => LegalLinks.openPrivacyPolicy(context),
                    child: Text(l10n.privacyPolicy),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context)
                          .pushReplacementNamed(LoginView.routeName);
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: RichText(
                      text: TextSpan(
                        text: l10n.alreadyHaveAnAccount,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: l10n.signIn,
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    ),
    );
  }

  Widget _buildLoginInfoCard(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.howToSignIn,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.yourUsernameWillBeGeneratedAutomatically,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          SelectableText(
            _usernamePreview.isEmpty
                ? l10n.usernameExample
                : _usernamePreview,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.formatFirstnameLastnameInLowerCaseWithout,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.toSignInUseThisUsernameAnd,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryDropdown(ColorScheme colorScheme) {
    // Trier les pays par nom pour un meilleur affichage
    final sortedCountries = _countries.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.textLight.withAlpha(20),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedCountry,
        decoration: InputDecoration(
          labelText: l10n.country,
          prefixIcon: Icon(Icons.flag_outlined, color: colorScheme.primary),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          labelStyle: TextStyle(color: AppColors.textSecondary),
        ),
        items: sortedCountries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Row(
              children: [
                Text(
                  _getCountryFlag(entry.key),
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 12),
                Text(entry.value),
              ],
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _selectedCountry = value;
            });
          }
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return l10n.pleaseSelectACountry;
          }
          return null;
        },
        dropdownColor: colorScheme.surface,
        style: TextStyle(color: colorScheme.onSurface),
        icon: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
        isExpanded: true,
      ),
    );
  }

  String _getCountryFlag(String countryCode) {
    // Convertir le code pays en emoji drapeau
    final codePoints = countryCode
        .toUpperCase()
        .split('')
        .map((char) => 127397 + char.codeUnitAt(0))
        .toList();
    return String.fromCharCodes(codePoints);
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ColorScheme colorScheme,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.textLight.withAlpha(20),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: colorScheme.primary),
          suffixIcon: suffixIcon,
          errorMaxLines: 2,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          labelStyle: TextStyle(color: AppColors.textSecondary),
        ),
        validator: validator ??
            (value) {
              if (value == null || value.isEmpty) {
                return l10n.thisFieldIsRequired;
              }
              if (controller == _emailController) {
                final RegExp emailRegExp = RegExp(
                  r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,6}$',
                );
                if (value.isNotEmpty && !emailRegExp.hasMatch(value)) {
                  return l10n.invalidEmail;
                }
              }
              return null;
            },
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final memberDto = CreateMemberDto(
          password: _passwordController.text,
          firstname: _firstnameController.text.trim(),
          lastname: _lastnameController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          phone: _completePhoneNumber.trim(),
          country: _selectedCountry,
        );

        final result =
            await Provider.of<AuthProvider>(context, listen: false)
                .registerPresident(memberDto);
        if (mounted) {
          if (result.isSuccess) {
            await _showRegistrationSuccessDialog(
              username: result.username ?? _usernamePreview,
              emailSent: result.emailSent,
              emailProvided: memberDto.email != null,
            );
            if (!mounted) return;
            Navigator.of(context).pushReplacementNamed(LoginView.routeName);
          } else if (result.isUserAlreadyExists) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.anAccountAlreadyExistsWithTheseDetails,
                ),
                backgroundColor: AppColors.error,
                action: SnackBarAction(
                  label: l10n.login,
                  textColor: Colors.white,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    if (!mounted) return;
                    Navigator.of(context)
                        .pushReplacementNamed(LoginView.routeName);
                  },
                ),
              ),
            );
          } else if (result.statusCode == 400) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.invalidInformationCheckTheFormFields,
                ),
                backgroundColor: AppColors.error,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.signUpFailed),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      } catch (e) {
        logger.severe('Error registering: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.signUpFailed),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _showRegistrationSuccessDialog({
    required String username,
    required bool emailSent,
    required bool emailProvided,
  }) async {
    final emailMessage = emailProvided
        ? emailSent
            ? l10n.aConfirmationEmailWithYourSignIn
            : l10n.yourEmailHasBeenSavedIfYou
        : l10n.writeDownYourUsernameWithoutAnEmail;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signUpComplete),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.youCanNowSignInWith),
            const SizedBox(height: 12),
            Text(l10n.username(username),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(l10n.passwordTheOneYouHaveJustChosen),
            const SizedBox(height: 12),
            Text(emailMessage),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.signIn),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _firstnameController.removeListener(_updateUsernamePreview);
    _lastnameController.removeListener(_updateUsernamePreview);
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
