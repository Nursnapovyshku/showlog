/// Route names as constants (R28). The first screen is decided by the
/// auth gate, so `/` shows either Login or the signed-in shell.
class Routes {
  const Routes._();

  static const String home = '/';
  static const String showDetail = '/show';
  static const String entryForm = '/entry-form';
  static const String about = '/about';
}
