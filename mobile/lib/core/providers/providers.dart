import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../database/app_database.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../services/ride_controller.dart';
import '../services/websocket_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final webSocketProvider = Provider<WebSocketService>((ref) => WebSocketService());

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn(scopes: ['email', 'profile']);
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.watch(apiClientProvider), ref.watch(googleSignInProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  AuthNotifier(this._api, this._google) : super(const AsyncValue.loading()) {
    _restore();
  }

  final ApiClient _api;
  final GoogleSignIn _google;

  Future<void> _restore() async {
    try {
      final token = await _api.getToken();
      if (token == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final user = await _api.getMe();
      state = AsyncValue.data(user);
    } catch (_) {
      await _api.clearToken();
      state = const AsyncValue.data(null);
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final account = await _google.signIn();
      if (account == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) throw Exception('No ID token from Google');
      final response = await _api.authGoogle(idToken);
      state = AsyncValue.data(response.user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    await _google.signOut();
    await _api.clearToken();
    state = const AsyncValue.data(null);
  }
}

final rideControllerProvider = ChangeNotifierProvider<RideController>((ref) {
  return RideController(
    api: ref.watch(apiClientProvider),
    ws: ref.watch(webSocketProvider),
    db: ref.watch(databaseProvider),
  );
});
