part of 'settings_screen.dart';

class _SettingsScreenState extends State<SettingsScreen> {
  static const _defaults = ['Abay', 'Satpayev'];
  bool _picking = false;

  Future<void> _capture() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final permission = await Permission.camera.request();
      if (!mounted) return;
      switch (permission) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
        case PermissionStatus.provisional:
          final photo = await ImagePicker().pickImage(
            source: ImageSource.camera,
            imageQuality: 85,
          );
          if (mounted && photo != null) {
            await context.read<AccountNotifier>().setPhoto(photo.path);
          }
        case PermissionStatus.denied:
          _message('Доступ к камере отклонён.');
        case PermissionStatus.restricted:
          _message('Камера ограничена настройками устройства.');
        case PermissionStatus.permanentlyDenied:
          await _cameraSettings();
      }
    } on PlatformException {
      if (mounted) _message('Не удалось открыть камеру.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _cameraSettings() async {
    final go = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Доступ к камере'),
        content: const Text('Разрешите доступ в настройках устройства.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Открыть настройки'),
          ),
        ],
      ),
    );
    if (go == true && !await openAppSettings() && mounted) {
      _message('Не удалось открыть настройки.');
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      await context.read<AccountNotifier>().signOut();
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountNotifier>();
    final settings = account.settings;
    final busy = account.busy || _picking;
    final photo = settings.photoPath;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _profile(context, photo, busy),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Тёмная тема'),
          value: settings.dark,
          onChanged: busy ? null : account.setDark,
        ),
        DropdownButtonFormField<String>(
          initialValue: _defaults.contains(settings.query)
              ? settings.query
              : _defaults.first,
          decoration: const InputDecoration(labelText: 'Поиск по умолчанию'),
          items: [
            for (final name in _defaults)
              DropdownMenuItem(value: name, child: Text(name)),
          ],
          onChanged: busy
              ? null
              : (value) {
                  if (value != null) account.setQuery(value);
                },
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('О приложении'),
          onTap: () => Navigator.pushNamed<void>(context, Routes.about),
        ),
        if (account.error case final error?) Text(apiMessage(error)),
        OutlinedButton(
          onPressed: busy ? null : _signOut,
          child: account.busy ? const BusyIndicator() : const Text('Выйти'),
        ),
      ],
    );
  }

  Widget _profile(BuildContext context, String? photo, bool busy) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            foregroundImage: photo == null ? null : FileImage(File(photo)),
            child: const Icon(Icons.person_outline, size: 36),
          ),
          const SizedBox(height: 8),
          Text('Демопрофиль', style: Theme.of(context).textTheme.titleLarge),
          TextButton.icon(
            onPressed: busy ? null : _capture,
            icon: _picking
                ? const BusyIndicator()
                : const Icon(Icons.camera_alt_outlined),
            label: const Text('Сделать фото'),
          ),
        ],
      ),
    ),
  );
}
