import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:treino_mais/services/auth_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/store_provider.dart';
import 'package:treino_mais/providers/battle_provider.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/providers/cardio_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

bool _lastLoggedIn = false;

final authSyncProvider = Provider<void>((ref) {
  final user = ref.watch(currentUserProvider);
  final isLoggedIn = user != null;

  if (isLoggedIn && !_lastLoggedIn) {
    _lastLoggedIn = true;
    CloudSync().setUid(user.uid);
    CloudSync().loadAll().then((_) {
      ref.invalidate(treinosProvider);
      ref.invalidate(historicoProvider);
      ref.invalidate(medidasProvider);
      ref.invalidate(perfilProvider);
      ref.invalidate(gamificacaoProvider);
      ref.invalidate(exerciciosProvider);
      ref.invalidate(missoesProvider);
      ref.invalidate(inventarioProvider);
      ref.invalidate(powerUpsAtivosProvider);
      ref.invalidate(progressaoProvider);
      ref.invalidate(aguaDiariaProvider);
      ref.invalidate(cardioProvider);
    });
  } else if (!isLoggedIn && _lastLoggedIn) {
    _lastLoggedIn = false;
    CloudSync().setUid(null);
  }
});

class AuthNotifier extends StateNotifier<User?> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(null) {
    _authService.authStateChanges.listen((user) {
      state = user;
    });
  }

  Future<void> login(String email, String password) async {
    await _authService.login(email, password);
  }

  Future<void> register(String email, String password) async {
    await _authService.register(email, password);
  }

  Future<void> logout() async {
    CloudSync().setUid(null);
    await _authService.logout();
  }

  Future<void> deleteAccount() async {
    await CloudSync().clearAll();
    await _authService.deleteAccount();
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
