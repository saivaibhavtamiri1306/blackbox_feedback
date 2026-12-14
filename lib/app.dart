import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/service_locator.dart';
import 'core/theme/blackbox_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/export/bloc/export_bloc.dart';
import 'features/feedback/bloc/feedback_bloc.dart';
import 'features/feedback/presentation/user_details_screen.dart';

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const CheckAuthStatus()),
        ),
        BlocProvider(create: (_) => sl<FeedbackBloc>()),
        BlocProvider(create: (_) => sl<ExportBloc>()),
      ],
      child: MaterialApp(
        title: 'BLACKBOX // QA OS',
        debugShowCheckedModeBanner: false,
        theme: BlackboxTheme.dark,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const UserDetailsScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
