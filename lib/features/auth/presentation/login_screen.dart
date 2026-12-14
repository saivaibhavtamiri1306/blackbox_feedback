import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/blackbox_theme.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: BlackboxColors.signalOrange,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return DotMatrixBackground(
            child: Stack(
              children: [
                Positioned(
                  top: -140,
                  left: 40,
                  right: 40,
                  child: Container(
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          BlackboxColors.signalOrange.withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: BlackboxColors.signalOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BLACKBOX // QA OS v1.0',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                color: BlackboxColors.bone,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'FIELD-OPS // SECURE',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10,
                                color: BlackboxColors.ash,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                          color: BlackboxColors.steelBorder,
                          height: 1,
                        ),
                        const Spacer(),
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            color: BlackboxColors.carbon,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: BlackboxColors.steelBorder,
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: BlackboxColors.signalOrange
                                    .withValues(alpha: 0.14),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.graphic_eq_rounded,
                            color: BlackboxColors.signalOrange,
                            size: 32,
                          ),
                        )
                            .animate()
                            .scale(duration: 420.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 28),
                        const Text(
                          'Record every flaw.\nLeave zero trace.',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            height: 1.08,
                            letterSpacing: -1.4,
                          ),
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        const SizedBox(height: 14),
                        const Text(
                          'Offline flight-recorder for field bugs, annotated visual evidence, and biometric-locked CSV extraction.',
                          style: TextStyle(
                            fontSize: 15,
                            color: BlackboxColors.ash,
                            height: 1.5,
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: 28),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: BlackboxColors.carbon.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: BlackboxColors.steelBorder),
                          ),
                          child: const Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: 8,
                            children: [
                              _TelemetryStatus(
                                label: 'SQLITE WAL',
                                value: 'OK',
                                dotColor: BlackboxColors.telemetryGreen,
                              ),
                              _TelemetryStatus(
                                label: 'MEDIASTORE',
                                value: 'ARMED',
                                dotColor: BlackboxColors.signalOrange,
                              ),
                              _TelemetryStatus(
                                label: 'VAULT',
                                value: 'LOCKED',
                                dotColor: BlackboxColors.signalOrange,
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 300.ms),
                        const Spacer(flex: 2),
                        ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () {
                                  HapticFeedback.mediumImpact();
                                  context
                                      .read<AuthBloc>()
                                      .add(const SignInWithGoogleRequested());
                                },
                          icon: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: BlackboxColors.obsidian,
                                  ),
                                )
                              : const Icon(Icons.login_rounded, size: 20),
                          label: Text(
                            isLoading
                                ? 'Authenticating Device Owner...'
                                : 'Authenticate Owner with Google',
                          ),
                        ).animate().fadeIn(delay: 380.ms).slideY(begin: 0.14),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            'KIOSK ACCESS RESTRICTED TO VERIFIED DEVICE OWNER',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: BlackboxColors.ash,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TelemetryStatus extends StatelessWidget {
  final String label;
  final String value;
  final Color dotColor;

  const _TelemetryStatus({
    required this.label,
    required this.value,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10,
            color: BlackboxColors.ash,
          ),
        ),
        const SizedBox(width: 5),
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: BlackboxColors.bone,
          ),
        ),
      ],
    );
  }
}
