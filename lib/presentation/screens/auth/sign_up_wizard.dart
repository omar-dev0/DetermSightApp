import 'package:flutter/material.dart';

import '../../../domain/entities/mobility_aid_type.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/repositories/auth_repository.dart';

String _digitsOnly(String s) => s.replaceAll(RegExp(r'\D'), '');

bool _isValidPhone(String s) => _digitsOnly(s).length >= 8;

class SignUpWizard extends StatefulWidget {
  const SignUpWizard({
    super.key,
    required this.authRepository,
    required this.onSignedUp,
  });

  final AuthRepository authRepository;
  final VoidCallback onSignedUp;

  @override
  State<SignUpWizard> createState() => _SignUpWizardState();
}

class _SignUpWizardState extends State<SignUpWizard> {
  final _pageController = PageController();
  int _page = 0;

  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _userPhone = TextEditingController();

  final _emergencyName = TextEditingController();
  final _emergencyRelationship = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _secondaryName = TextEditingController();
  final _secondaryPhone = TextEditingController();

  final _visualDescription = TextEditingController();
  final _medicalNotes = TextEditingController();

  MobilityAidType _mobilityAid = MobilityAidType.whiteCane;
  bool _extraVerbal = true;
  bool _reducedMotion = false;

  final _formKeys = [GlobalKey<FormState>(), GlobalKey<FormState>()];

  bool _busy = false;
  String? _errorMessage;

  static const _inputDense = InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  );

  @override
  void dispose() {
    _pageController.dispose();
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _userPhone.dispose();
    _emergencyName.dispose();
    _emergencyRelationship.dispose();
    _emergencyPhone.dispose();
    _secondaryName.dispose();
    _secondaryPhone.dispose();
    _visualDescription.dispose();
    _medicalNotes.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_page == 0) {
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _next() async {
    setState(() => _errorMessage = null);
    if (!(_formKeys[_page].currentState?.validate() ?? false)) {
      return;
    }
    if (_page < 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    if (!(_formKeys[1].currentState?.validate() ?? false)) {
      return;
    }

    final profile = UserProfile(
      email: _email.text.trim().toLowerCase(),
      displayName: _displayName.text.trim(),
      userPhone: _userPhone.text.trim(),
      emergencyContactName: _emergencyName.text.trim(),
      emergencyContactRelationship: _emergencyRelationship.text.trim(),
      emergencyContactPhone: _emergencyPhone.text.trim(),
      secondaryEmergencyName: _secondaryName.text.trim().isEmpty
          ? null
          : _secondaryName.text.trim(),
      secondaryEmergencyPhone: _secondaryPhone.text.trim().isEmpty
          ? null
          : _secondaryPhone.text.trim(),
      visualConditionDescription: _visualDescription.text.trim(),
      mobilityAid: _mobilityAid,
      prefersExtraVerbalDetail: _extraVerbal,
      prefersReducedMotionUi: _reducedMotion,
      allergiesOrMedicalNotes: _medicalNotes.text.trim().isEmpty
          ? null
          : _medicalNotes.text.trim(),
    );

    setState(() => _busy = true);
    try {
      await widget.authRepository.signUp(
        email: _email.text.trim(),
        password: _password.text,
        profile: profile,
      );
      if (!mounted) {
        return;
      }
      widget.onSignedUp();
    } on StateError catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _errorMessage = 'Could not create account. Try again.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: 'Create account, step ${_page + 1} of 2',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepDots(page: _page, count: 2),
          const SizedBox(height: 6),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                _buildAccountStep(theme),
                _buildSafetyStep(theme),
              ],
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              label: _errorMessage!,
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _page == 0 || _busy ? null : _goBack,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _busy ? null : _next,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_page == 1 ? 'Create account' : 'Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAccountStep(ThemeData theme) {
    return SingleChildScrollView(
      child: Form(
        key: _formKeys[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Account',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Saved on this device until you connect a server.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _displayName,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: _inputDense.copyWith(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.badge_outlined, size: 20),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: _inputDense.copyWith(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter your email' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: _inputDense.copyWith(
                labelText: 'Password (6+ chars)',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              ),
              validator: (v) {
                if (v == null || v.length < 6) {
                  return 'Use at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmPassword,
              obscureText: true,
              textInputAction: TextInputAction.next,
              decoration: _inputDense.copyWith(
                labelText: 'Confirm password',
                prefixIcon: const Icon(Icons.verified_user_outlined, size: 20),
              ),
              validator: (v) {
                if (v != _password.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _userPhone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: _inputDense.copyWith(
                labelText: 'Your mobile',
                prefixIcon: const Icon(Icons.phone_android_rounded, size: 20),
              ),
              validator: (v) {
                if (v == null || !_isValidPhone(v)) {
                  return 'At least 8 digits';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyStep(ThemeData theme) {
    return SingleChildScrollView(
      child: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Safety & access',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Emergency contact, then how we should guide you.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Emergency',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emergencyName,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDense.copyWith(
                labelText: 'Contact name',
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a contact name'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emergencyRelationship,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDense.copyWith(
                labelText: 'Relationship',
                hintText: 'e.g. partner, parent',
                prefixIcon: const Icon(Icons.favorite_outline_rounded, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter relationship'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emergencyPhone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: _inputDense.copyWith(
                labelText: 'Emergency phone',
                prefixIcon: const Icon(Icons.sos_rounded, size: 20),
              ),
              validator: (v) {
                if (v == null || !_isValidPhone(v)) {
                  return 'Valid emergency number';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Text(
              'Backup (optional)',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _secondaryName,
              textInputAction: TextInputAction.next,
              decoration: _inputDense.copyWith(
                labelText: 'Second name',
                prefixIcon: const Icon(Icons.person_add_alt_1_outlined, size: 20),
              ),
              validator: (v) {
                final name = v?.trim() ?? '';
                final phone = _secondaryPhone.text.trim();
                if (name.isEmpty && phone.isEmpty) {
                  return null;
                }
                if (name.isEmpty) {
                  return 'Name or clear phone';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _secondaryPhone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: _inputDense.copyWith(
                labelText: 'Second phone',
                prefixIcon: const Icon(Icons.phone_callback_outlined, size: 20),
              ),
              validator: (v) {
                final name = _secondaryName.text.trim();
                final phone = v?.trim() ?? '';
                if (name.isEmpty && phone.isEmpty) {
                  return null;
                }
                if (!_isValidPhone(phone)) {
                  return 'Valid backup number';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Guidance',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _visualDescription,
              textInputAction: TextInputAction.next,
              maxLines: 2,
              decoration: _inputDense.copyWith(
                alignLabelWithHint: true,
                labelText: 'Your sight (short)',
                hintText: 'e.g. blind, low vision',
                prefixIcon: const Icon(Icons.visibility_outlined, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Add a short note'
                  : null,
            ),
            const SizedBox(height: 8),
            DropdownMenuFormField<MobilityAidType>(
              initialSelection: _mobilityAid,
              label: const Text('Travel aid'),
              leadingIcon: const Icon(Icons.accessible_forward_rounded, size: 20),
              dropdownMenuEntries: MobilityAidType.values
                  .map(
                    (e) => DropdownMenuEntry<MobilityAidType>(
                      value: e,
                      label: e.label,
                    ),
                  )
                  .toList(),
              onSelected: (v) {
                if (v != null) {
                  setState(() => _mobilityAid = v);
                }
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('Extra spoken detail', style: theme.textTheme.bodyMedium),
              subtitle: Text(
                'More turn and obstacle detail',
                style: theme.textTheme.bodySmall,
              ),
              value: _extraVerbal,
              onChanged: _busy ? null : (v) => setState(() => _extraVerbal = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('Reduce motion', style: theme.textTheme.bodyMedium),
              subtitle: Text(
                'Less animation',
                style: theme.textTheme.bodySmall,
              ),
              value: _reducedMotion,
              onChanged: _busy ? null : (v) => setState(() => _reducedMotion = v),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _medicalNotes,
              textInputAction: TextInputAction.done,
              maxLines: 2,
              decoration: _inputDense.copyWith(
                alignLabelWithHint: true,
                labelText: 'Medical notes (optional)',
                hintText: 'For responders if you want',
                prefixIcon:
                    const Icon(Icons.medical_information_outlined, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Step ${page + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final active = i == page;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 6,
            width: active ? 22 : 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: active ? scheme.primary : scheme.outlineVariant,
            ),
          );
        }),
      ),
    );
  }
}
