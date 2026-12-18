import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/prefs_keys.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/books/book_repository.dart';
import 'features/books/books_cache.dart';
import 'features/books/books_model.dart';
import 'features/books/fake_book_repository.dart';
import 'features/books/http_book_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';

/// The composition root: the only file that names an Http… class.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  // Read before runApp: the first frame has the right theme and screen.
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(PrefsKeys.dark) ?? false;
  final onboarded = await prefs.getBool(PrefsKeys.onboarded) ?? false;
  final subject = await prefs.getString(PrefsKeys.defaultSubject);
  final photo = await prefs.getString(PrefsKeys.photoPath);
  final devHost = kDebugMode
      ? await prefs.getString(PrefsKeys.devShelfHost)
      : null; // the developer switch does not exist in release
  const store = SecureStore();
  final token = await store.readToken();

  final api = ApiClient(store);
  final BookRepository books = Env.useFakes
      ? FakeBookRepository(pageSize: 3) // 5 books: shows paging offline
      : HttpBookRepository(api, BooksCache(), host: Env.catalogHost);
  final ShelfRepository shelf = Env.useFakes
      ? FakeShelfRepository()
      : HttpShelfRepository(
          api,
          host: devHost ?? Env.shelfHost,
          path: Env.shelfPath,
        );
  final AuthRepository auth = Env.useFakes
      ? FakeAuthRepository()
      : HttpAuthRepository(api, host: Env.authHost);

  runApp(
    MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: books),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            onboarded: onboarded,
            defaultSubject: subject,
            photoPath: photo,
            devShelfHost: devHost,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(auth, store, token: token),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final m = BooksModel(books, subject: subject);
            unawaited(m.load());
            return m;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final m = ShelfModel(shelf);
            unawaited(m.load());
            return m;
          },
        ),
      ],
      child: App(signedIn: token != null, onboarded: onboarded),
    ),
  );
}
