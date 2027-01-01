import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _apiTokenKey = 'sanctum_api_token';
  static const _apiBaseUrl = 'http://10.0.2.2:8000/api/v1';

  static final FirebaseAuth _firebase = FirebaseAuth.instance;
  static final GoogleSignIn _google = GoogleSignIn.instance;
  static final Future<void> _googleInit = _google.initialize();

  /// Keeps SQLite cart data scoped to the currently signed-in Firebase user.
  static String get cartUserId => _firebase.currentUser?.uid ?? 'wfash_guest';

  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _firebase.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return _exchangeFirebaseToken(result.user!);
  }

  Future<Map<String, dynamic>> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _firebase.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user!.updateDisplayName(name.trim());
    await result.user!.reload();

    return _exchangeFirebaseToken(_firebase.currentUser!);
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    await _googleInit;

    final account = await _google.authenticate();
    final googleAuth = account.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final result = await _firebase.signInWithCredential(credential);
    return _exchangeFirebaseToken(result.user!);
  }

  Future<Map<String, dynamic>> _exchangeFirebaseToken(User user) async {
    final idToken = await user.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Firebase tidak memberikan ID token.');
    }

    final response = await http.post(
      Uri.parse('$_apiBaseUrl/auth/firebase-login'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'id_token': idToken}),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      throw Exception(data['message'] ?? 'Login ke server gagal.');
    }

    final apiToken = data['token'] as String?;
    if (apiToken == null || apiToken.isEmpty) {
      throw Exception('Server tidak mengembalikan token API.');
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_apiTokenKey, apiToken);

    return data;
  }

  static Future<String> readApiToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_apiTokenKey) ?? '';
  }

  Future<Map<String, dynamic>> getCurrentProfile() async {
    final apiToken = await readApiToken();
    if (apiToken.isEmpty) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final response = await http.get(
      Uri.parse('$_apiBaseUrl/profile'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $apiToken',
      },
    );
    final body = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 400 || body is! Map) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Profil gagal dimuat.'
            : 'Profil gagal dimuat.',
      );
    }
    return Map<String, dynamic>.from(body);
  }

  static Future<bool> hasSavedSession() async {
    final apiToken = await readApiToken();
    return _firebase.currentUser != null && apiToken.isNotEmpty;
  }

  Future<void> signOut() async {
    final preferences = await SharedPreferences.getInstance();
    final apiToken = preferences.getString(_apiTokenKey);

    try {
      if (apiToken != null && apiToken.isNotEmpty) {
        await http
            .post(
              Uri.parse('$_apiBaseUrl/auth/logout'),
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer $apiToken',
              },
            )
            .timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Sesi lokal tetap dihapus meskipun backend tidak terjangkau.
    }

    await preferences.remove(_apiTokenKey);

    try {
      await _googleInit;
      await _google.signOut();
    } catch (_) {
      // Tetap lanjut keluar dari Firebase.
    }

    await _firebase.signOut();
  }
}
