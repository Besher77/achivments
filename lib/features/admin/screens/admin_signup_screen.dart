import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/app_settings_provider.dart';
import '../../../widgets/custom_text_field.dart';

class AdminSignUpScreen extends ConsumerStatefulWidget {
  const AdminSignUpScreen({super.key});

  @override
  ConsumerState<AdminSignUpScreen> createState() => _AdminSignUpScreenState();
}

class _AdminSignUpScreenState extends ConsumerState<AdminSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  DateTime? _selectedBirthday;

  Future<void> _selectDate(BuildContext context) async {
    final locale = ref.read(languageProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthday ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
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

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).confirmPassword + ' ' + AppLocalizations.of(context).doesNotMatch)),
      );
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
      final userId = await authService.signUpAdmin(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        identityNumber: _identityNumberController.text.trim(),
        password: _passwordController.text,
        birthday: _selectedBirthday!,
      );

      if (userId != null && mounted) {
        // Navigate to admin dashboard
        Navigator.of(context).pushReplacementNamed('/admin/dashboard');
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
          SnackBar(content: Text('${AppLocalizations.of(context).error}: $e')),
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
      appBar: AppBar(
        title: Text(locale.adminSignUp),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              
              // Full Name
              CustomTextField(
                label: locale.fullName,
                controller: _fullNameController,
                validator: (value) => ValidationUtils.validateRequired(value, locale.fullName),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              
              // Email (Optional)
              CustomTextField(
                label: '${locale.email} (${locale.optional})',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value != null && value.isNotEmpty 
                    ? ValidationUtils.validateEmail(value) 
                    : null,
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              
              // Identity Number
              CustomTextField(
                label: locale.identityNumber,
                controller: _identityNumberController,
                validator: (value) => ValidationUtils.validateRequired(value, locale.identityNumber),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              
              // Password
              CustomTextField(
                label: locale.password,
                controller: _passwordController,
                obscureText: _obscurePassword,
                validator: (value) => ValidationUtils.validatePassword(value),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              
              // Confirm Password
              CustomTextField(
                label: locale.confirmPassword,
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                validator: (value) => ValidationUtils.validateRequired(value, locale.confirmPassword),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              
              // Birthday
              InkWell(
                onTap: () => _selectDate(context),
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
                child: Text(locale.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

