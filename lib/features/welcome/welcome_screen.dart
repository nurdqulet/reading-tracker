import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../settings/settings_model.dart';

/// The first launch: what the app does in three lines, and one button.
/// Shown once — the flag lives in shared_preferences.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _start(BuildContext context) async {
    final nav = Navigator.of(context);
    final signedIn = context.read<AuthModel>().signedIn;
    await context.read<SettingsModel>().finishOnboarding();
    // Replace, so Back does not return to the welcome screen.
    unawaited(nav.pushReplacementNamed(signedIn ? Routes.home : Routes.login));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        // Scrolls: the largest system font still reaches the button.
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.auto_stories, size: 72),
            const SizedBox(height: 16),
            Text(
              'Reading Tracker',
              style: text.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Find a book, put it on your shelf, see how far you got.',
              style: text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const _Point(
              icon: Icons.search,
              text: 'Find: search millions of books on Open Library.',
            ),
            const _Point(
              icon: Icons.bookmarks_outlined,
              text: 'My shelf: what you want to read, read now, have read.',
            ),
            const _Point(
              icon: Icons.insights,
              text: 'Stats: pages, ratings and books finished this year.',
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => unawaited(_start(context)),
              child: const Text('Get started'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: Icon(icon), title: Text(text));
}
