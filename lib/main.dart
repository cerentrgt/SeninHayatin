import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/language.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/app_scope.dart';
import 'services/auth_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final services = AppServices.live();
  await language.load();
  await services.theme.load();
  await services.reminder.load();
  runApp(MemoryNotebookApp(services: services));
}

class MemoryNotebookApp extends StatelessWidget {
  const MemoryNotebookApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => AppScope(
    services: services,
    child: LanguageScope(
      builder: (context) => ValueListenableBuilder(
        valueListenable: services.theme,
        builder: (context, mode, _) => MaterialApp(
          title: 'Senin Hayatın',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          locale: language.current.locale,
          supportedLocales: [for (final l in AppLanguage.values) l.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const AuthGate(),
        ),
      ),
    ),
  );
}

/// Oturum açıksa uygulamayı, değilse karşılama ekranını gösterir.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _auth = AppScope.of(context).auth;
  late final Stream<AppUser?> _users = _auth.userChanges;

  @override
  Widget build(BuildContext context) => StreamBuilder<AppUser?>(
    stream: _users,
    initialData: _auth.currentUser,
    builder: (context, snapshot) {
      final user = snapshot.data;
      return user == null
          ? const WelcomeScreen()
          // Anahtar sayesinde hesap değişince önceki hesabın ekranları kalmaz.
          : HomeShell(key: ValueKey(user.uid), user: user);
    },
  );
}
