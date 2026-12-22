import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

/// Screen 7: version (N), build mode, Fake/Real, environment, hosts,
/// licences — from package_info_plus and Env (R41, F17).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once here — never a Future created inside build.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  static String get _catalogueHost =>
      Env.useFakes ? 'none (fake data)' : Env.catalogueHost;

  static String get _watchlistHost {
    if (Env.useFakes) return 'none (fake data)';
    if (Env.watchlistHost.isEmpty) return 'not configured (env/prod.json)';
    return '${Env.watchlistHost}${Env.watchlistPath}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              const ListTile(
                leading: Icon(Icons.live_tv),
                title: Text('ShowLog'),
                subtitle: Text('Track the TV shows you watch.'),
              ),
              ListTile(title: const Text('Version'), subtitle: Text(version)),
              ListTile(
                title: const Text('Build mode'),
                subtitle: Text(_buildMode),
              ),
              ListTile(
                title: const Text('Data mode'),
                subtitle: Text(Env.modeLabel),
              ),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                title: const Text('Catalogue host'),
                subtitle: Text(_catalogueHost),
              ),
              ListTile(
                title: const Text('Watchlist host'),
                subtitle: Text(_watchlistHost),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'ShowLog',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
