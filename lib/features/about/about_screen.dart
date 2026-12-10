import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Which build am I holding? Version, mode, environment, hosts, licences.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // A field, not a call in build(): the platform is asked once.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snap) {
          final info = snap.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(title: const Text('Version'), subtitle: Text(version)),
              const ListTile(title: Text('Build mode'), subtitle: Text(mode)),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.useFakes ? '${Env.name} · fakes' : Env.name),
              ),
              const ListTile(
                title: Text('Hosts'),
                subtitle: Text(
                  'catalogue ${Env.catalogHost}\n'
                  'shelf ${Env.shelfHost}\n'
                  'sign-in ${Env.authHost}',
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Reading Tracker',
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
