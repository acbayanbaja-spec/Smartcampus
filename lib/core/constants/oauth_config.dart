/// **Web only:** OAuth 2.0 Web client ID ending in `.apps.googleusercontent.com`.
///
/// Find it in Firebase Console → Project settings → Your apps → **Web** app,
/// or Google Cloud Console → APIs & Services → Credentials → **Web client**.
///
/// Pass at build/run time:
/// `flutter run -d chrome --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com`
///
/// Also set the same value in `web/index.html` in the `google-signin-client_id` meta tag
/// (required for Google Sign-In on Flutter Web).
const String kGoogleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '',
);
