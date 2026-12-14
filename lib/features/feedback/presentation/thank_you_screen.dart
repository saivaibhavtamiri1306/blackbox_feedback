import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/routing/slide_page_route.dart';
import '../../../core/services/device_info_service.dart';
import '../../../core/theme/blackbox_theme.dart';
import '../../export/bloc/export_bloc.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import 'user_details_screen.dart';

class ThankYouScreen extends StatefulWidget {
  final String bugTitle;
  final int mediaCount;

  const ThankYouScreen({
    super.key,
    required this.bugTitle,
    required this.mediaCount,
  });

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen> {
  static const int _redirectSeconds = 4;
  int _remaining = _redirectSeconds;
  String _shortDevice = 'ANDROID DEVICE';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    sl<DeviceInfoService>().getDeviceSummary().then((s) {
      if (mounted) {
        setState(() => _shortDevice = s.split('|').first.trim().toUpperCase());
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        _redirectNow();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _redirectNow() {
    _timer?.cancel();
    context.read<FeedbackBloc>().add(const ResetFeedbackForm());
    Navigator.pushAndRemoveUntil(
      context,
      SlideFadeRoute(page: const UserDetailsScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _extractSeverity() {
    final match = RegExp(r'^\[(P[0-3]\s+\w+)\]').firstMatch(widget.bugTitle);
    return match?.group(1) ?? 'P2 MED';
  }

  @override
  Widget build(BuildContext context) {
    final count = context.read<ExportBloc>().state.totalEntries + 1;
    final ticketNo = count.toString().padLeft(3, '0');

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: DotMatrixBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: BlackboxColors.telemetryGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'BLACKBOX // COMMITTED',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'SQLITE WAL',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: BlackboxColors.telemetryGreen,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ClipPath(
                    clipper: const _TicketClipper(notchRadius: 12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: BlackboxColors.carbon,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: BlackboxColors.steelBorder),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: BlackboxColors.telemetryGreen
                                  .withValues(alpha: 0.14),
                              border: Border.all(
                                color: BlackboxColors.telemetryGreen
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: BlackboxColors.telemetryGreen,
                              size: 34,
                            ),
                          ).animate().scale(
                                duration: 480.ms,
                                curve: Curves.elasticOut,
                              ),
                          const SizedBox(height: 18),
                          const Text(
                            'Incident Recorded.',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'TICKET #BBX-$ticketNo  •  SAVED TO SQLITE WAL',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10.5,
                              color: BlackboxColors.ash,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: List.generate(
                              24,
                              (i) => Expanded(
                                child: Container(
                                  height: 1,
                                  color: i.isEven
                                      ? BlackboxColors.steelBorder
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: BlackboxColors.obsidian,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: BlackboxColors.steelBorder),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _ReceiptCell(
                                        'SEVERITY',
                                        _extractSeverity(),
                                        valueColor: BlackboxColors.signalOrange,
                                      ),
                                    ),
                                    Expanded(
                                      child: _ReceiptCell(
                                        'MEDIA',
                                        '${widget.mediaCount} FILES SAVED',
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(
                                  color: BlackboxColors.steelBorder,
                                  height: 20,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child:
                                          _ReceiptCell('DEVICE', _shortDevice),
                                    ),
                                    const Expanded(
                                      child: _ReceiptCell(
                                        'STORAGE',
                                        'MEDIASTORE OK',
                                        valueColor:
                                            BlackboxColors.telemetryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const SizedBox(
                            height: 28,
                            width: 180,
                            child: CustomPaint(painter: BarcodeStripPainter()),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn().slideY(begin: 0.08),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AUTO-RESETTING KIOSK IN $_remaining.0s',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: BlackboxColors.bone,
                        ),
                      ),
                      Text(
                        'RESET // ACTIVE',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: BlackboxColors.signalOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: 0.0),
                    duration: const Duration(seconds: _redirectSeconds),
                    builder: (context, val, child) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: val,
                        minHeight: 7,
                        backgroundColor: BlackboxColors.carbon,
                        valueColor: const AlwaysStoppedAnimation(
                          BlackboxColors.signalOrange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BlackboxColors.bone,
                      minimumSize: const Size.fromHeight(54),
                      side: const BorderSide(color: BlackboxColors.steelBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _redirectNow,
                    child: const Text('Log Next Incident Now →'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReceiptCell(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 9.5,
            color: BlackboxColors.ash,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: valueColor ?? BlackboxColors.bone,
          ),
        ),
      ],
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  final double notchRadius;
  const _TicketClipper({required this.notchRadius});

  @override
  Path getClip(Size size) {
    final notchY = size.height * 0.48;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, notchY - notchRadius)
      ..arcToPoint(
        Offset(size.width, notchY + notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, notchY + notchRadius)
      ..arcToPoint(
        Offset(0, notchY - notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
