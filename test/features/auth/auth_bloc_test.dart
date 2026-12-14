import 'package:blackbox_feedback/features/auth/bloc/auth_bloc.dart';
import 'package:blackbox_feedback/features/auth/bloc/auth_event.dart';
import 'package:blackbox_feedback/features/auth/bloc/auth_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth firebaseAuth;
  late MockGoogleSignIn googleSignIn;
  late MockUser user;

  setUp(() {
    firebaseAuth = MockFirebaseAuth();
    googleSignIn = MockGoogleSignIn();
    user = MockUser();
    when(() => user.uid).thenReturn('uid-123');
    when(() => user.email).thenReturn('owner@remotewizard.com');
  });

  blocTest<AuthBloc, AuthState>(
    'emits AuthAuthenticated when an existing owner session is active',
    setUp: () => when(() => firebaseAuth.currentUser).thenReturn(user),
    build: () => AuthBloc(
      firebaseAuth: firebaseAuth,
      googleSignIn: googleSignIn,
    ),
    act: (bloc) => bloc.add(const CheckAuthStatus()),
    expect: () => [AuthAuthenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'emits AuthUnauthenticated when user cancels Google Sign-In dialog',
    setUp: () => when(() => googleSignIn.signIn()).thenAnswer((_) async => null),
    build: () => AuthBloc(
      firebaseAuth: firebaseAuth,
      googleSignIn: googleSignIn,
    ),
    act: (bloc) => bloc.add(const SignInWithGoogleRequested()),
    expect: () => [
      const AuthLoading(),
      const AuthUnauthenticated(),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'signs out of both GoogleSignIn and FirebaseAuth on SignOutRequested',
    setUp: () {
      when(() => googleSignIn.signOut()).thenAnswer((_) async => null);
      when(() => firebaseAuth.signOut()).thenAnswer((_) async {});
    },
    build: () => AuthBloc(
      firebaseAuth: firebaseAuth,
      googleSignIn: googleSignIn,
    ),
    act: (bloc) => bloc.add(const SignOutRequested()),
    verify: (_) {
      verify(() => googleSignIn.signOut()).called(1);
      verify(() => firebaseAuth.signOut()).called(1);
    },
    expect: () => [const AuthUnauthenticated()],
  );
}
