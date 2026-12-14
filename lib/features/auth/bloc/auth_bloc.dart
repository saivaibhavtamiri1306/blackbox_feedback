import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;

  AuthBloc({
    required this.firebaseAuth,
    required this.googleSignIn,
  }) : super(const AuthInitial()) {
    on<CheckAuthStatus>((event, emit) {
      final user = firebaseAuth.currentUser;
      emit(user != null ? AuthAuthenticated(user) : const AuthUnauthenticated());
    });

    on<SignInWithGoogleRequested>((event, emit) async {
      emit(const AuthLoading());
      try {
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          emit(const AuthUnauthenticated());
          return;
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final userCred = await firebaseAuth.signInWithCredential(credential);
        if (userCred.user != null) {
          emit(AuthAuthenticated(userCred.user!));
        } else {
          emit(const AuthError('Sign-in failed. Please try again.'));
        }
      } catch (e) {
        emit(AuthError('Google Sign-In error: $e'));
      }
    });

    on<SignOutRequested>((event, emit) async {
      await googleSignIn.signOut();
      await firebaseAuth.signOut();
      emit(const AuthUnauthenticated());
    });
  }
}
