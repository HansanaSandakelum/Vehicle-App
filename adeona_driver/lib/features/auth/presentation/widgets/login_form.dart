import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/repository/mock_auth_repository.dart';
import '../providers/auth_provider.dart';
import 'demo_credentials_card.dart';

/// Email/username + password form with validation, show/hide password,
/// loading state and an error message.
///
/// "ConsumerStatefulWidget" = a StatefulWidget that can also use Riverpod
/// (`ref`). We keep form-only things (loading, error, show password) as
/// local state here because no other screen needs them.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    // Controllers hold resources: always dispose them.
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return; // no double submit
    FocusScope.of(context).unfocus(); // hide keyboard
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authProvider.notifier)
          .login(
            login: _loginController.text.trim(),
            password: _passwordController.text,
          );
      // Lets Android/iOS offer to save the password.
      TextInput.finishAutofillContext();
      // Success: nothing else to do; the router opens Home automatically.
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Could not sign in. Please try again.');
      }
    } finally {
      // "mounted" = this widget is still on screen (it isn't after success).
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fillDemoCredentials() {
    _loginController.text = MockAuthRepository.demoEmail;
    _passwordController.text = MockAuthRepository.demoPassword;
    setState(() => _errorMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      // AutofillGroup lets password managers fill both fields together.
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              ErrorBanner(message: _errorMessage!),
              const SizedBox(height: 20),
            ],
            AppTextField(
              label: 'Username',
              controller: _loginController,
              hint: 'Your username',
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              enabled: !_isLoading,
              validator: (v) => Validators.required(v, 'your username'),
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Password',
              controller: _passwordController,
              hint: 'Enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              enabled: !_isLoading,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => Validators.required(v, 'your password'),
              suffix: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Sign in',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            if (AppConfig.useMockData) ...[
              const SizedBox(height: 20),
              DemoCredentialsCard(
                onUse: _isLoading ? null : _fillDemoCredentials,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
