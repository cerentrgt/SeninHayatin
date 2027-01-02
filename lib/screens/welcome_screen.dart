import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/language.dart';
import '../widgets/sky.dart';
import 'auth_screens.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open(Widget screen) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Sky(
                time: DateTime.now(),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 48, 28, 0),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Senin\nHayatın',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 52,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Anılarını sakla, hayallerini takip et, aklındakileri not al.'
                          .tr,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => open(const RegisterScreen()),
                      child: Text('Hesap oluştur'.tr),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => open(const LoginScreen()),
                      child: Text('Giriş yap'.tr),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
