import 'package:flutter/material.dart';

/// Shown only when the list came from the cache: "saved 2 h ago".
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, this.now});

  final DateTime savedAt;
  final DateTime? now; // for tests

  static String age(Duration d) => switch (d) {
    Duration(inMinutes: < 1) => 'just now',
    Duration(inHours: < 1) => '${d.inMinutes} min ago',
    Duration(inDays: < 1) => '${d.inHours} h ago',
    _ => '${d.inDays} d ago',
  };

  @override
  Widget build(BuildContext context) {
    final ago = age((now ?? DateTime.now()).difference(savedAt));
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: Text('Offline — showing the list saved $ago.'),
      actions: const [SizedBox.shrink()],
    );
  }
}
