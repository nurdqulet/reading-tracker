import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

/// Debug builds only (the caller checks kDebugMode): point the shelf at
/// another host on an installed phone. A --dart-define cannot do that —
/// it is fixed when the app is built.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  static const _hosts = [Env.shelfHost, 'example.invalid'];

  Future<void> _pick(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Shelf API host'),
        children: [
          for (final h in _hosts)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(h),
              child: Text(h),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await settings.setDevShelfHost(picked == Env.shelfHost ? null : picked);
    messenger.showSnackBar(
      const SnackBar(content: Text('Restart the app to use the new host')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final host =
        context.select((SettingsModel s) => s.devShelfHost) ?? Env.shelfHost;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: shelf host'),
      subtitle: Text(host),
      onTap: () => unawaited(_pick(context)),
    );
  }
}
