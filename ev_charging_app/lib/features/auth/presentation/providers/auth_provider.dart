import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({User? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;

  AuthNotifier() : super(const AuthState()) {
    _auth.authStateChanges().listen((user) {
      state = state.copyWith(user: user);
    });
  }

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true);
    await _auth.verifyPhoneNumber(
      phoneNumber: '+886${phone.substring(1)}',
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        state = state.copyWith(isLoading: false, error: e.message);
      },
      codeSent: (verificationId, _) {
        _verificationId = verificationId;
        state = state.copyWith(isLoading: false);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<void> verifyOtp(String phone, String otp) async {
    if (_verificationId == null) throw Exception('請先發送驗證碼');
    state = state.copyWith(isLoading: true);
    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: otp,
    );
    await _auth.signInWithCredential(credential);
    state = state.copyWith(isLoading: false);
  }

  Future<void> register({
    required String name,
    required String phone,
    required String carModel,
    required double batteryCapacityKwh,
    required String connectorType,
  }) async {
    // After OTP verification, update user profile
    await _auth.currentUser?.updateDisplayName(name);
    // Store vehicle info via backend API
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
