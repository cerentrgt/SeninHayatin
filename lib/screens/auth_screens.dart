import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../services/app_scope.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';

String? _emailProblem(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'E-posta adresini yaz'.tr;
  return RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)
      ? null
      : 'E-posta adresi geçerli görünmüyor'.tr;
}

/// Giriş, kayıt ve şifre sıfırlama formlarının ortak davranışı.
mixin _AuthForm<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  String? error;

  AuthService get auth => AppScope.of(context).auth;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit(
    Future<void> Function() action, {
    VoidCallback? onDone,
  }) async {
    if (!formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    String? problem;
    try {
      await action();
    } on AuthFailure catch (e) {
      problem = e.message;
    } catch (e) {
      debugPrint('Giriş işlemi başarısız: $e');
      problem = 'Bir şeyler ters gitti. Tekrar dene.'.tr;
    }
    if (!mounted) return;
    setState(() {
      busy = false;
      error = problem;
    });
    if (problem == null) (onDone ?? _backToStart)();
  }

  /// Giriş yapılınca altta açık olan ana sayfaya döner.
  void _backToStart() => Navigator.popUntil(context, (r) => r.isFirst);

  Widget form({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
              children: [
                Text(title, style: theme.textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget emailField() => TextFormField(
    controller: email,
    validator: _emailProblem,
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
    textInputAction: TextInputAction.next,
    autocorrect: false,
    decoration: InputDecoration(labelText: 'E-posta'.tr),
  );

  Widget errorText() => error == null
      ? const SizedBox(height: 20)
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        );

  Widget submitButton(String label, VoidCallback onPressed) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Text(label),
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.isNew,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool isNew;
  final VoidCallback onSubmitted;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onFieldSubmitted: (_) => widget.onSubmitted(),
    validator: (value) {
      if (value == null || value.isEmpty) return 'Şifreni yaz'.tr;
      return widget.isNew && value.length < 6
          ? 'Şifre en az 6 karakter olmalı'.tr
          : null;
    },
    decoration: InputDecoration(
      labelText: 'Şifre'.tr,
      helperText: widget.isNew ? 'En az 6 karakter'.tr : null,
      suffixIcon: IconButton(
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        tooltip: _hidden ? 'Şifreyi göster'.tr : 'Şifreyi gizle'.tr,
      ),
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with _AuthForm {
  void _submit() => submit(() => auth.signIn(email.text.trim(), password.text));

  @override
  Widget build(BuildContext context) => form(
    title: 'Tekrar hoş geldin'.tr,
    subtitle: 'Kaldığın yerden devam et.'.tr,
    children: [
      emailField(),
      const SizedBox(height: 16),
      _PasswordField(controller: password, isNew: false, onSubmitted: _submit),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ResetPasswordScreen(email: email.text.trim()),
            ),
          ),
          child: Text('Şifremi unuttum'.tr),
        ),
      ),
      errorText(),
      submitButton('Giriş yap'.tr, _submit),
    ],
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with _AuthForm {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() => submit(
    () => auth.register(_name.text.trim(), email.text.trim(), password.text),
  );

  @override
  Widget build(BuildContext context) => form(
    title: 'Hesap oluştur'.tr,
    subtitle: 'Anıların yalnızca senin hesabında görünür.'.tr,
    children: [
      TextFormField(
        controller: _name,
        validator: (v) => v == null || v.trim().isEmpty ? 'Adını yaz'.tr : null,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        decoration: InputDecoration(labelText: 'Adın'.tr),
      ),
      const SizedBox(height: 16),
      emailField(),
      const SizedBox(height: 16),
      _PasswordField(controller: password, isNew: true, onSubmitted: _submit),
      errorText(),
      submitButton('Hesap oluştur'.tr, _submit),
    ],
  );
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with _AuthForm {
  @override
  void initState() {
    super.initState();
    email.text = widget.email;
  }

  @override
  Widget build(BuildContext context) => form(
    title: 'Şifreni sıfırla'.tr,
    subtitle:
        'E-postana yeni şifre belirlemen için bir bağlantı gönderelim.'.tr,
    children: [
      emailField(),
      errorText(),
      submitButton(
        'Bağlantı gönder'.tr,
        () => submit(
          () => auth.sendPasswordReset(email.text.trim()),
          onDone: () {
            showMessage(
              context,
              'Bu e-postayla bir hesap varsa bağlantı gönderildi. Spam klasörüne de bak.'
                  .tr,
            );
            Navigator.pop(context);
          },
        ),
      ),
    ],
  );
}
