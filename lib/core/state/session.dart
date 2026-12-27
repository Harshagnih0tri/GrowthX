import 'package:flutter/foundation.dart';

import '../storage/token_storage.dart';

/// Ends the current login from anywhere in the app.
///
/// main.dart rebuilds the whole app when [version] changes. That sends the
/// user back to the login screen and also drops all cached data, so the next
/// account never sees the previous account's habits or chat.
class Session {
  Session._();

  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static bool _ending = false;

  static Future<void> end() async {
    // Several requests can fail with 401 at the same time. Only act once.
    if (_ending) return;
    _ending = true;
    try {
      await TokenStorage.deleteToken();
      version.value++;
    } finally {
      _ending = false;
    }
  }
}
