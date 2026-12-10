import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../books/widgets/subject_chips.dart';
import 'settings_model.dart';
import 'widgets/dev_host_tile.dart';
import 'widgets/profile_photo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final nav = Navigator.of(context);
    await auth.signOut(); // deletes the token
    unawaited(nav.pushNamedAndRemoveUntil(Routes.login, (_) => false));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhoto(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: (v) => unawaited(s.setDark(v)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String?>(
              initialValue: s.defaultSubject,
              decoration: const InputDecoration(
                labelText: 'Default subject in the catalogue',
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Any'),
                ),
                for (final MapEntry(:key, :value)
                    in SubjectChips.subjects.entries)
                  DropdownMenuItem<String?>(value: key, child: Text(value)),
              ],
              onChanged: (v) => unawaited(s.setDefaultSubject(v)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () =>
                unawaited(Navigator.of(context).pushNamed(Routes.about)),
          ),
          if (kDebugMode) const DevHostTile(), // never in a release build
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => unawaited(_signOut(context)),
          ),
        ],
      ),
    );
  }
}
