import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/app_settings_provider.dart';
import '../../../widgets/custom_text_field.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  DateTime? _selectedBirthday;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _selectBirthday(BuildContext context) async {
    final locale = ref.read(languageProvider);
    final initialDate = _selectedBirthday ?? DateTime.now().subtract(const Duration(days: 365 * 10));
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: locale == AppConstants.languageArabic ? const Locale('ar') : const Locale('en'),
    );
    if (picked != null) {
      setState(() {
        _selectedBirthday = picked;
      });
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedBirthday == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).birthday + ' ' + AppLocalizations.of(context).required)),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = await ref.read(authServiceInitializedProvider.future);
      final userId = await authService.signUp(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        identityNumber: _identityNumberController.text.trim(),
        password: _passwordController.text,
        birthday: _selectedBirthday!,
      );

      if (userId != null && mounted) {
        // Navigate to home
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).identityNumberExists)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).somethingWentWrong)),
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

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _identityNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final isRTL = ref.watch(languageProvider) == AppConstants.languageArabic;
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth < 360 ? 16.0 : 24.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: screenWidth < 360 ? 20 : 40),
                Text(
                  locale.signUp,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // Full Name
                CustomTextField(
                  label: locale.fullName,
                  controller: _fullNameController,
                  validator: (value) => ValidationUtils.validateFullName(value),
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                ),
                const SizedBox(height: 16),
                
                // Email (optional)
                CustomTextField(
                  label: '${locale.email} (${locale.optional})',
                  controller: _emailController,
                  validator: (value) => ValidationUtils.validateEmail(value),
                  keyboardType: TextInputType.emailAddress,
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                ),
                const SizedBox(height: 16),
                
                // Identity Number
                CustomTextField(
                  label: locale.identityNumber,
                  controller: _identityNumberController,
                  validator: (value) => ValidationUtils.validateIdentityNumber(value),
                  keyboardType: TextInputType.number,
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                ),
                const SizedBox(height: 16),
                
                // Password
                CustomTextField(
                  label: locale.password,
                  controller: _passwordController,
                  validator: (value) => ValidationUtils.validatePassword(value),
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Confirm Password
                CustomTextField(
                  label: locale.confirmPassword,
                  controller: _confirmPasswordController,
                  validator: (value) => ValidationUtils.validatePasswordConfirmation(
                    value,
                    _passwordController.text,
                  ),
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Birthday
                InkWell(
                  onTap: () => _selectBirthday(context),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: locale.birthday,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _selectedBirthday != null
                          ? '${_selectedBirthday!.day}/${_selectedBirthday!.month}/${_selectedBirthday!.year}'
                          : locale.selectDate,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Sign Up Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(locale.signUp),
                ),
                const SizedBox(height: 16),
                
                // Login Link
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
                  child: Text('${locale.login}?'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
