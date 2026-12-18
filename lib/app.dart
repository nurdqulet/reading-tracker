import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/about/about_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/books/book.dart';
import 'features/books/book_detail_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/shelf/entry_form_screen.dart';
import 'features/shelf/shelf_entry.dart';
import 'features/welcome/welcome_screen.dart';

/// The one MaterialApp: theme from settings, every route by its name.
class App extends StatelessWidget {
  const App({super.key, required this.signedIn, this.onboarded = true});

  /// Read from secure storage before runApp: login or the catalogue.
  final bool signedIn;

  /// Read from prefs before runApp: false on the first launch only.
  final bool onboarded;

  static Route<dynamic>? _route(RouteSettings s) {
    final Widget screen = switch ((s.name, s.arguments)) {
      (Routes.welcome, _) => const WelcomeScreen(),
      (Routes.login, _) => const LoginScreen(),
      (Routes.home, _) => const HomeScreen(),
      (Routes.book, final Book book) => BookDetailScreen(book: book),
      (Routes.entryForm, final ShelfEntry entry) => EntryFormScreen(
        initial: entry,
      ),
      (Routes.about, _) => const AboutScreen(),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute<dynamic>(builder: (_) => screen, settings: s);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select((SettingsModel s) => s.dark);
    return MaterialApp(
      title: 'Reading Tracker',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      initialRoute: switch ((onboarded, signedIn)) {
        (false, _) => Routes.welcome, // first launch
        (true, true) => Routes.home,
        (true, false) => Routes.login,
      },
      // initialRoute '/login' alone would also push '/' (HomeScreen) under
      // it, and Back on the sign-in screen would skip the sign-in. Start
      // with exactly one route.
      onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))!],
      onGenerateRoute: _route,
    );
  }
}
