import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/routing/slide_page_route.dart';
import '../../../core/theme/blackbox_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../../export/bloc/export_bloc.dart';
import '../../export/bloc/export_event.dart';
import '../../export/bloc/export_state.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import 'bug_description_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackBloc>().state;
    if (draft.status == FeedbackStatus.editing) {
      _nameCtrl.text = draft.userName;
      _emailCtrl.text = draft.userEmail;
      _contactCtrl.text = draft.userContact;
    }
    _nameCtrl.addListener(_refreshPass);
    _emailCtrl.addListener(_refreshPass);
    _contactCtrl.addListener(_refreshPass);
    context.read<ExportBloc>().add(const LoadExportOverview());
  }

  void _refreshPass() => setState(() {});

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  void _openVaultSheet(String ownerEmail) {
    HapticFeedback.selectionClick();
    context.read<ExportBloc>().add(const LoadExportOverview());
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BlackboxColors.carbon,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: BlackboxColors.steelBorder),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<ExportBloc>(),
        child: _BlackboxVaultSheet(ownerEmail: ownerEmail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final ownerEmail = authState is AuthAuthenticated
        ? (authState.user.email ?? 'owner')
        : 'owner';

    return Scaffold(
      body: DotMatrixBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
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
                      'BLACKBOX // 01 OF 03',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    BlocBuilder<ExportBloc, ExportState>(
                      builder: (context, expState) => InkWell(
                        onTap: () => _openVaultSheet(ownerEmail),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: BlackboxColors.carbon,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: BlackboxColors.steelBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.fingerprint_rounded,
                                size: 16,
                                color: BlackboxColors.signalOrange,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'VAULT • ${expState.totalEntries.toString().padLeft(2, '0')}',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Sign out owner',
                      onPressed: () => context
                          .read<AuthBloc>()
                          .add(const SignOutRequested()),
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 19,
                        color: BlackboxColors.ash,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                BlocBuilder<ExportBloc, ExportState>(
                  builder: (context, expState) {
                    final nextTicket =
                        (expState.totalEntries + 1).toString().padLeft(3, '0');
                    final displayName = _nameCtrl.text.trim().isEmpty
                        ? 'Awaiting Reporter...'
                        : _nameCtrl.text.trim();
                    final displayMeta = [
                      if (_emailCtrl.text.trim().isNotEmpty)
                        _emailCtrl.text.trim(),
                      if (_contactCtrl.text.trim().isNotEmpty)
                        _contactCtrl.text.trim(),
                    ].join('  |  ');

                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1A1A20), Color(0xFF101014)],
                        ),
                        border: Border.all(color: BlackboxColors.steelBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: BlackboxColors.obsidian,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: BlackboxColors.steelBorder,
                                  ),
                                ),
                                child: Text(
                                  'REPORTER PASS // #BBX-$nextTicket',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    color: BlackboxColors.ash,
                                    letterSpacing: 0.9,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _nameCtrl.text.trim().isNotEmpty
                                      ? BlackboxColors.signalOrange
                                      : BlackboxColors.steelBorder,
                                  shape: BoxShape.circle,
                                  boxShadow: _nameCtrl.text.trim().isNotEmpty
                                      ? [
                                          BoxShadow(
                                            color: BlackboxColors.signalOrange
                                                .withValues(alpha: 0.6),
                                            blurRadius: 10,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                              color: _nameCtrl.text.trim().isEmpty
                                  ? BlackboxColors.ash
                                  : BlackboxColors.bone,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            displayMeta.isEmpty
                                ? 'owner: $ownerEmail'
                                : displayMeta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11,
                              color: BlackboxColors.ash,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const SizedBox(
                            height: 22,
                            width: 140,
                            child: CustomPaint(painter: BarcodeStripPainter()),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.06);
                  },
                ),
                const SizedBox(height: 26),
                const _FieldLabel('01 // FULL NAME'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Ananya Sharma'),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter reporter full name'
                      : null,
                ),
                const SizedBox(height: 18),
                const _FieldLabel('02 // EMAIL ADDRESS'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      const InputDecoration(hintText: 'ananya@example.com'),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email address'
                      : null,
                ),
                const SizedBox(height: 18),
                const _FieldLabel('03 // CONTACT NUMBER'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _contactCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(hintText: '+91 98765 43210'),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Enter a valid contact number'
                      : null,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    HapticFeedback.lightImpact();
                    context.read<FeedbackBloc>().add(UpdateUserDetails(
                          name: _nameCtrl.text,
                          email: _emailCtrl.text,
                          contact: _contactCtrl.text,
                        ));
                    Navigator.push(
                      context,
                      SlideFadeRoute(page: const BugDescriptionScreen()),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Continue to Diagnostics'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 19),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        color: BlackboxColors.ash,
        letterSpacing: 1.0,
      ),
    );
  }
}

class BarcodeStripPainter extends CustomPainter {
  const BarcodeStripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = BlackboxColors.ash.withValues(alpha: 0.55);
    const widths = [2, 1, 3, 1, 1, 4, 2, 1, 2, 3, 1, 2, 1, 3, 2, 1, 4, 1, 2, 2];
    double x = 0;
    for (int i = 0; i < widths.length && x < size.width; i++) {
      final w = widths[i] * 2.2;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w + 2.0;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlackboxVaultSheet extends StatelessWidget {
  final String ownerEmail;
  const _BlackboxVaultSheet({required this.ownerEmail});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExportBloc, ExportState>(
      builder: (context, state) {
        final busy = state.status == ExportStatus.authenticating ||
            state.status == ExportStatus.exporting;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: BlackboxColors.steelBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: BlackboxColors.obsidian,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: BlackboxColors.steelBorder),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: BlackboxColors.signalOrange,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Biometric CSV Vault',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${state.totalEntries} FLIGHT LOGS IN SQLITE WAL',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: BlackboxColors.ash,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (state.status == ExportStatus.success)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color:
                          BlackboxColors.telemetryGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: BlackboxColors.telemetryGreen
                            .withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EXTRACTION COMPLETE // MEDIASTORE OK',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: BlackboxColors.telemetryGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${state.savedFileName}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'SHA-256: ${state.sha256Hash}',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: BlackboxColors.ash,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (state.status == ExportStatus.failure &&
                    state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      state.errorMessage!,
                      style: const TextStyle(
                        color: BlackboxColors.signalOrange,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BlackboxColors.signalOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: busy
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          context
                              .read<ExportBloc>()
                              .add(TriggerBiometricCsvExport(ownerEmail));
                        },
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.fingerprint_rounded),
                  label: Text(
                    state.status == ExportStatus.authenticating
                        ? 'Verify Fingerprint / PIN...'
                        : state.status == ExportStatus.exporting
                            ? 'Writing CSV to Downloads...'
                            : 'Unlock & Export CSV to Downloads',
                  ),
                ),
                if (state.recentExports.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'RECENT EXTRACTION AUDIT LOG',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      color: BlackboxColors.ash,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...state.recentExports.take(3).map(
                        (log) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: BlackboxColors.telemetryGreen,
                          ),
                          title: Text(
                            '${log['record_count']} rows • ${log['file_name']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'SHA-256: ${log['sha256_hash']}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: BlackboxColors.ash,
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
