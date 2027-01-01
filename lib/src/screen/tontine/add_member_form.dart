import '../../localization/l10n.dart';
import '../../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../providers/models/member.dart';
import '../../providers/models/enum/role.dart';
import '../../services/error_catchable.dart';
import '../services/dto/member_dto.dart';
import '../services/member_service.dart';
import '../../utils/dialog_utils.dart';
import '../member/widgets/member_warning.dart';

class AddMemberForm extends StatefulWidget {
  final Function(CreateMemberDto) onSubmit;
  final bool showPassword;
  final List<Member>? existingMembers;

  const AddMemberForm({
    super.key,
    required this.onSubmit,
    this.showPassword = false,
    this.existingMembers,
  });

  @override
  State<AddMemberForm> createState() => _AddMemberFormState();
}

class _AddMemberFormState extends State<AddMemberForm> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController(text: 'FR');
  String _completePhoneNumber = '';
  final _memberService = MemberService();
  final _searchUsernameController = TextEditingController();
  bool _isSearchMode = false;
  bool _checking = false;
  Member? _selectedMember;
  List<Role> _selectedRoles = [Role.TONTINARD];

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: Text(l10n.searchForAnExistingUser),
            value: _isSearchMode,
            onChanged: (bool value) {
              setState(() {
                _isSearchMode = value;
                _selectedMember = null;
                _searchUsernameController.clear();
                if (value) {
                  _clearFields();
                }
              });
            },
          ),
          const SizedBox(height: 16),
          if (_isSearchMode) ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchUsernameController,
                    decoration: InputDecoration(
                      labelText: l10n.usersUsername,
                      border: const OutlineInputBorder(),
                      hintText: l10n.enterTheUsername,
                      suffixIcon: _searchUsernameController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchUsernameController.clear();
                                setState(() {
                                  _selectedMember = null;
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () async {
                    final member = await _memberService.getMemberByUsername(
                      _searchUsernameController.text,
                    );
                    setState(() {
                      _selectedMember = member;
                      if (_selectedMember != null) {
                        _firstnameController.text =
                            _selectedMember?.firstname ?? '';
                        _lastnameController.text =
                            _selectedMember?.lastname ?? '';
                        _emailController.text = _selectedMember?.email ?? '';
                        _phoneController.text = _selectedMember?.phone ?? '';
                        _countryController.text =
                            _selectedMember?.country ?? '';
                      } else {
                        showAppSnackBar(
                          context,
                          message: l10n.userNotFound,
                          backgroundColor: AppColors.warning,
                        );
                      }
                    });
                  },
                ),
              ],
            ),
            if (_selectedMember != null)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(
                      '${_selectedMember?.firstname} ${_selectedMember?.lastname}'),
                  subtitle: Text(_selectedMember?.user?.username ?? ''),
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  onTap: () {
                    _handleSubmit();
                  },
                ),
              ),
          ] else ...[
            if (widget.showPassword) ...[
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: l10n.password2,
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.thisFieldIsRequired;
                  }
                  if (value.length < 8) {
                    return l10n.thePasswordMustContainAtLeast82;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _firstnameController,
              decoration: InputDecoration(
                labelText: l10n.firstName2,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.thisFieldIsRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lastnameController,
              decoration: InputDecoration(
                labelText: l10n.lastName2,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.thisFieldIsRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: l10n.email,
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final RegExp emailRegExp = RegExp(
                    r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,6}$',
                  );
                  if (!emailRegExp.hasMatch(value)) {
                    return l10n.invalidEmail;
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            IntlPhoneField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: l10n.phone2,
                border: OutlineInputBorder(),
              ),
              initialCountryCode: 'FR',
              onChanged: (phone) {
                _completePhoneNumber = phone.completeNumber;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _countryController,
              decoration: InputDecoration(
                labelText: l10n.country,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Sélection des rôles
            _buildRoleSelection(),
          ],
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            onPressed: _handleSubmit,
            child:
                Text(_isSearchMode ? l10n.addTheMember : l10n.createAndAdd),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.rolesOptional,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Role.values.map((role) {
            final isSelected = _selectedRoles.contains(role);
            final isRoleOccupied = _isRoleOccupiedByExistingMembers(role);
            final canSelect = !isRoleOccupied || isSelected;

            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(role.displayName),
                  if (isRoleOccupied && !isSelected) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        l10n.taken,
                        style: TextStyle(
                          fontSize: 8,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              selected: isSelected,
              onSelected: canSelect
                  ? (selected) {
                      setState(() {
                        if (selected) {
                          if (!_selectedRoles.contains(role)) {
                            _selectedRoles.add(role);
                          }
                        } else {
                          // Ne pas permettre de retirer TONTINARD
                          if (role != Role.TONTINARD) {
                            _selectedRoles.remove(role);
                          }
                        }
                      });
                    }
                  : null,
              selectedColor: role.color.withAlpha(30),
              checkmarkColor: role.color,
              labelStyle: TextStyle(
                color: canSelect
                    ? (isSelected ? role.color : AppColors.textSecondary)
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.defaultLabel(Role.TONTINARD.displayName),
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  void _clearFields() {
    _firstnameController.clear();
    _lastnameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _countryController.text = 'FR';
    _searchUsernameController.clear();
    _selectedRoles = [Role.TONTINARD];
  }

  Future<bool> checkIfUserExists(String username) async {
    final user = await _memberService.getUserByUsername(username);
    return user != null;
  }

  String _generateUsername() {
    return '${_firstnameController.text.toLowerCase()}.${_lastnameController.text.toLowerCase()}';
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_isSearchMode) {
        if (_selectedMember == null) {
          showAppSnackBar(
            context,
            message: l10n.searchForAUserFirst,
            backgroundColor: AppColors.warning,
          );
          return;
        }
        final member = _selectedMember!;
        if (_checking) return;
        _checking = true;
        final confirmed = await confirmReportedMember(context, member)
            .whenComplete(() => _checking = false);
        if (!confirmed) return;
        // La recherche a pu changer pendant la confirmation.
        if (!mounted || _selectedMember != member) return;
        final memberDto = CreateMemberDto(
          existingMemberId: _selectedMember!.id,
          username: _selectedMember!.user?.username ?? '',
          firstname: _selectedMember?.firstname ?? '',
          lastname: _selectedMember?.lastname ?? '',
          email: _selectedMember?.email,
          phone: _selectedMember?.phone ?? '',
          country: _selectedMember?.country ?? 'FR',
          roles: _selectedRoles,
        );
        widget.onSubmit(memberDto);
      } else {
        final username = _generateUsername();
        try {
          final userExists = await _memberService.getUserByUsername(username);

          if (userExists != null) {
            if (!mounted) return;
            showAppSnackBar(
              context,
              message: l10n.aUserWithThisNameAlreadyExists,
              backgroundColor: AppColors.error,
            );
            return;
          }

          final memberDto = CreateMemberDto(
            username: username,
            password: widget.showPassword ? _passwordController.text : null,
            firstname: _firstnameController.text,
            lastname: _lastnameController.text,
            email:
                _emailController.text.isNotEmpty ? _emailController.text : null,
            phone: _completePhoneNumber.isNotEmpty
                ? _completePhoneNumber
                : _phoneController.text,
            country: _countryController.text,
            roles: _selectedRoles,
          );

          widget.onSubmit(memberDto);
        } catch (e) {
          if (!mounted) return;
          if (e == ErrorCatchable.USER_ALREADY_EXISTS) {
            showAppSnackBar(
              context,
              message: l10n.aUserWithThisNameAlreadyExists,
              backgroundColor: AppColors.error,
            );
          } else {
            showAppSnackBar(
              context,
              message: l10n.unableToCheckTheUser,
              backgroundColor: AppColors.error,
            );
          }

          _clearFields();
        }
      }
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _searchUsernameController.dispose();
    super.dispose();
  }

  bool _isRoleOccupiedByExistingMembers(Role role) {
    if (role == Role.TONTINARD) {
      return false; // TONTINARD peut être attribué à plusieurs membres
    }
    if (widget.existingMembers == null) return false;

    return widget.existingMembers!.any((member) {
      return member.user?.roles?.contains(role) ?? false;
    });
  }
}
