import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen(this.package, {super.key});

  final PackageInfo package;

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    final version = '${package.version} (${package.buildNumber})';
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Image.asset(
              'assets/brand/passenger.png',
              width: 72,
              height: 72,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'BIRGE Commute Planner',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          ListTile(title: const Text('Версия'), subtitle: Text(version)),
          const ListTile(title: Text('Сборка'), subtitle: Text(mode)),
          const ListTile(title: Text('Окружение'), subtitle: Text(Env.name)),
          ListTile(
            title: const Text('Каталог'),
            subtitle: Text(Env.catalogue?.host ?? 'Адрес не задан'),
          ),
          ListTile(
            title: const Text('Поездки'),
            subtitle: Text(
              Env.useFakeCommutes
                  ? 'Демо · до закрытия приложения'
                  : Env.crud?.host ?? 'Адрес не задан',
            ),
          ),
          const ListTile(
            title: Text('Данные мест'),
            subtitle: Text('© OpenStreetMap contributors, ODbL · Photon'),
          ),
          ListTile(
            title: const Text('Лицензии'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'BIRGE Commute Planner',
              applicationVersion: version,
            ),
          ),
        ],
      ),
    );
  }
}
