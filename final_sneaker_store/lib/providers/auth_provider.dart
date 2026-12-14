import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/user_session.dart';
import '../services/secure_store.dart';

/// Profile sign-in. The session is restored from encrypted storage on start.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._store);

  final SecureStore _store;
  UserSession? _session;
  bool _restoring = true;

  UserSession? get session => _session;
  bool get isSignedIn => _session != null;
  bool get isRestoring => _restoring;

  Future<void> restore() async {
    try {
      _session = await _store.readSession();
    } catch (_) {
      _session = null;
    }
    _restoring = false;
    notifyListeners();
  }

  Future<void> signIn({required String name, required String email}) async {
    final session = UserSession(
      name: name.trim(),
      email: email.trim(),
      token: _demoToken(email),
    );
    await _store.writeSession(session);
    _session = session;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _store.clear();
    _session = null;
    notifyListeners();
  }

  /// There is no auth server in this project, so a local token stands in for
  /// the one a backend would return. It is still stored only encrypted.
  String _demoToken(String email) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return base64Url.encode(utf8.encode('${email.trim()}:$stamp'));
  }
}
