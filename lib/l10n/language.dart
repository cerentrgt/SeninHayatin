import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'en.dart';

enum AppLanguage {
  turkish('tr', 'Türkçe'),
  english('en', 'English');

  const AppLanguage(this.code, this.label);
  final String code;

  /// Dilin kendi dilindeki adı; çevrilmez.
  final String label;

  Locale get locale => Locale(code);
}

/// Uygulamanın dili. Seçim yapılmadıysa telefonun dilini izler; Türkçe olmayan
/// telefonlarda İngilizce kullanılır.
class LanguageSetting extends ChangeNotifier {
  static const _key = 'language';

  AppLanguage? _chosen;

  /// Kullanıcının seçtiği dil; telefonla aynı ise null.
  AppLanguage? get chosen => _chosen;

  AppLanguage get current {
    final chosen = _chosen;
    if (chosen != null) return chosen;
    final phone = WidgetsBinding.instance.platformDispatcher.locale;
    return phone.languageCode == 'tr'
        ? AppLanguage.turkish
        : AppLanguage.english;
  }

  Future<void> load() async {
    final code = (await SharedPreferences.getInstance()).getString(_key);
    final saved = AppLanguage.values.where((l) => l.code == code);
    _chosen = saved.isEmpty ? null : saved.first;
    notifyListeners();
  }

  Future<void> choose(AppLanguage? value) async {
    _chosen = value;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    if (value == null) {
      await preferences.remove(_key);
    } else {
      await preferences.setString(_key, value.code);
    }
  }

  void _phoneChanged() {
    if (_chosen == null) notifyListeners();
  }
}

final language = LanguageSetting();

/// Metinler kodda Türkçe yazılır, İngilizceleri en.dart dosyasındadır.
extension Translate on String {
  String get tr =>
      language.current == AppLanguage.turkish ? this : english[this] ?? this;

  /// Çevirir ve `{n}` gibi yerleri doldurur. İngilizcede tekil ve çoğul için
  /// `{n:day|days}` yazılabilir.
  String trWith(Map<String, Object> values) => tr.replaceAllMapped(
    RegExp(r'\{(\w+)(?::([^|}]*)\|([^}]*))?\}'),
    (m) =>
        m[2] == null ? '${values[m[1]]}' : (values[m[1]] == 1 ? m[2]! : m[3]!),
  );
}

/// Dil değişince altındaki bütün ekranları, açık sayfayı kapatmadan yeniler.
class LanguageScope extends StatefulWidget {
  const LanguageScope({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<LanguageScope> createState() => _LanguageScopeState();
}

class _LanguageScopeState extends State<LanguageScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    language.addListener(_refresh);
  }

  @override
  void dispose() {
    language.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => language._phoneChanged();

  void _refresh() {
    void markAll(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markAll);
    }

    markAll(context as Element);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
