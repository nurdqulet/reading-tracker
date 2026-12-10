/// The only file that knows the build-time variable names.
///
/// Values are baked in by `--dart-define` / `--dart-define-from-file` when
/// the app is built (see env/*.json); they cannot change while it runs.
abstract final class Env {
  /// local, staging or prod: shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// true: the whole app runs on Fake… repositories, no network at all.
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// The public read-only catalogue.
  static const catalogHost = String.fromEnvironment(
    'CATALOG_HOST',
    defaultValue: 'openlibrary.org',
  );

  /// Our CRUD collection on MockAPI.io.
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: '6b1a74f59db001fe3a89831b.mockapi.io',
  );
  static const shelfPath = String.fromEnvironment(
    'SHELF_PATH',
    defaultValue: '/api/v1/shelf',
  );

  /// Sign-in with a real JWT.
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}
