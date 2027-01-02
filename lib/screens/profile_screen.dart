import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../services/app_scope.dart';
import '../services/auth_service.dart';
import '../services/reminder_service.dart';
import '../widgets/common.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, required this.radius});

  final AppUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final photo = user.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.secondary,
      foregroundImage: hasPhoto ? NetworkImage(photo) : null,
      // Fotoğraf açılamazsa altındaki baş harf görünür.
      onForegroundImageError: hasPhoto ? (_, _) {} : null,
      child: user.name.isEmpty
          ? Icon(Icons.person, size: radius, color: scheme.onSecondary)
          : Text(
              user.name.characters.first,
              style: TextStyle(
                fontSize: radius * 0.9,
                fontWeight: FontWeight.w700,
                color: scheme.onSecondary,
              ),
            ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AppServices _services = AppScope.of(context);
  late AppUser _user = _services.auth.currentUser!;

  Future<void> _rename() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(name: _user.name),
    );
    if (name == null || name == _user.name) return;
    try {
      await _services.auth.updateName(name);
      if (mounted) setState(() => _user = _services.auth.currentUser!);
    } on AuthFailure catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  Future<void> _signOut() async {
    final yes = await confirm(
      context,
      title: 'Çıkış yapılsın mı?'.tr,
      message: 'Kayıtların silinmez, tekrar girince burada olur.'.tr,
      action: 'Çıkış yap'.tr,
    );
    if (!yes || !mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    await _services.reminder.pause();
    await _services.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Profil'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              UserAvatar(user: _user, radius: 34),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _user.name.isEmpty ? 'Adını ekle'.tr : _user.name,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(_user.email),
                  ],
                ),
              ),
              IconButton(
                onPressed: _rename,
                tooltip: 'Adını değiştir'.tr,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text('Görünüm'.tr, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ValueListenableBuilder(
            valueListenable: _services.theme,
            builder: (context, mode, _) => SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.light, label: Text('Açık'.tr)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Koyu'.tr)),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Telefon'.tr),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) => _services.theme.choose(s.first),
            ),
          ),
          const SizedBox(height: 32),
          Text('Dil'.tr, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          SegmentedButton<AppLanguage?>(
            showSelectedIcon: false,
            segments: [
              for (final l in AppLanguage.values)
                ButtonSegment(value: l, label: Text(l.label)),
              ButtonSegment(value: null, label: Text('Telefon'.tr)),
            ],
            selected: {language.chosen},
            onSelectionChanged: (s) => language.choose(s.first),
          ),
          const SizedBox(height: 32),
          const _ReminderTile(),
          const SizedBox(height: 32),
          Text('Kayıtların nerede?'.tr, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Anıların ve hayallerin hesabında saklanır, başka telefondan girince de görünür. Notların yalnızca bu telefonda durur; uygulamayı kaldırırsan silinir.'
                .tr,
            style: const TextStyle(height: 1.5),
          ),
          const SizedBox(height: 32),
          OutlinedButton(onPressed: _signOut, child: Text('Çıkış yap'.tr)),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.name});

  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Adını değiştir'.tr),
    content: TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      onSubmitted: (_) => _save(),
      decoration: InputDecoration(labelText: 'Adın'.tr),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Vazgeç'.tr),
      ),
      TextButton(onPressed: _save, child: Text('Kaydet'.tr)),
    ],
  );
}

/// Akşam hatırlatmasını açar, kapatır ve saatini değiştirir.
class _ReminderTile extends StatelessWidget {
  const _ReminderTile();

  Future<void> _set(BuildContext context, TimeOfDay? time) async {
    final reminder = AppScope.of(context).reminder;
    String? problem;
    try {
      if (time == null) {
        await reminder.turnOff();
      } else if (!await reminder.turnOn(time)) {
        problem =
            'Bildirim izni kapalı. Telefonun ayarlarından Senin Hayatın için açabilirsin.'
                .tr;
      }
    } catch (e) {
      debugPrint('Hatırlatma ayarlanamadı: $e');
      problem = 'Hatırlatma ayarlanamadı. Tekrar dene.'.tr;
    }
    if (problem != null && context.mounted) showMessage(context, problem);
  }

  Future<void> _pick(BuildContext context, TimeOfDay current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: 'Hatırlatma saati'.tr,
    );
    if (time != null && context.mounted) await _set(context, time);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ValueListenableBuilder(
      valueListenable: AppScope.of(context).reminder,
      builder: (context, time, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Akşam hatırlatması'.tr, style: text.titleLarge),
            subtitle: Text('O gün anı yazdıysan bildirim gelmez.'.tr),
            value: time != null,
            onChanged: (on) =>
                _set(context, on ? ReminderSetting.defaultTime : null),
          ),
          if (time != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _pick(context, time),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.schedule),
                label: Text(
                  'Her gün {time}'.trWith({'time': time.format(context)}),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
