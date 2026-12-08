import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';

/// Login page layout. The form logic lives in [LoginForm].
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Center + scroll view: centered on tall screens, scrollable when
        // the keyboard opens on small screens.
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440), // tablets
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginHeader(),
                  const SizedBox(height: 36),
                  const LoginForm(),
                  const SizedBox(height: 32),
                  Text(
                    'Adeona Vehicle Management System',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
