import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/routing/slide_page_route.dart';
import '../../../core/services/device_info_service.dart';
import '../../../core/theme/blackbox_theme.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import 'media_collection_screen.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _severity = 'P1 HIGH';
  String _deviceSummary = 'READING HARDWARE TELEMETRY...';

  static const _severities = ['P3 LOW', 'P2 MED', 'P1 HIGH', 'P0 CRIT'];
  static const _quickTags = ['UI Glitch', 'Crash', 'Latency', 'Checkout', 'Auth'];

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackBloc>().state;
    if (draft.bugTitle.isNotEmpty) {
      final match =
          RegExp(r'^\[(P[0-3]\s+\w+)\]\s*(.*)$').firstMatch(draft.bugTitle);
      if (match != null) {
        _severity = match.group(1)!;
        _titleCtrl.text = match.group(2)!;
      } else {
        _titleCtrl.text = draft.bugTitle;
      }
    }
    _descCtrl.text = draft.bugDescription;

    sl<DeviceInfoService>().getDeviceSummary().then((summary) {
      if (mounted) setState(() => _deviceSummary = summary);
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _insertQuickTag(String tag) {
    HapticFeedback.selectionClick();
    final current = _titleCtrl.text.trim();
    if (!current.contains(tag)) {
      _titleCtrl.text = current.isEmpty ? '$tag: ' : '$current ($tag)';
      _titleCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _titleCtrl.text.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DotMatrixBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'BLACKBOX // 02 OF 03',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'DIAGNOSTICS',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: BlackboxColors.signalOrange,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Log the anomaly.',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.9,
                  ),
                ).animate().fadeIn().slideY(begin: 0.08),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: BlackboxColors.carbon,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: BlackboxColors.steelBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.memory_rounded,
                        size: 16,
                        color: BlackboxColors.telemetryGreen,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _deviceSummary,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10.5,
                            color: BlackboxColors.ash,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'SEVERITY LEVEL',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: BlackboxColors.ash,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _severities.map((level) {
                    final selected = _severity == level;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _severity = level);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(
                            right: level == _severities.last ? 0 : 8,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? BlackboxColors.signalOrange
                                    .withValues(alpha: 0.16)
                                : BlackboxColors.carbon,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? BlackboxColors.signalOrange
                                  : BlackboxColors.steelBorder,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              level,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? BlackboxColors.signalOrange
                                    : BlackboxColors.ash,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickTags.map((tag) {
                    return ActionChip(
                      backgroundColor: BlackboxColors.carbon,
                      side: const BorderSide(color: BlackboxColors.steelBorder),
                      label: Text(
                        '+ $tag',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: BlackboxColors.bone,
                        ),
                      ),
                      onPressed: () => _insertQuickTag(tag),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ISSUE SUMMARY',
                    hintText: 'Checkout button freezes on UPI screen',
                  ),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Provide a short issue summary'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 6,
                  maxLength: 600,
                  decoration: const InputDecoration(
                    labelText: 'REPRODUCTION STEPS & NOTES',
                    alignLabelWithHint: true,
                    hintText:
                        '1. Added item to cart\n2. Tapped Pay Now\n3. Screen froze for 10s',
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Add at least 10 characters of diagnostic detail'
                      : null,
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    HapticFeedback.lightImpact();
                    context.read<FeedbackBloc>().add(UpdateBugDetails(
                          title: '[$_severity] ${_titleCtrl.text.trim()}',
                          description: _descCtrl.text.trim(),
                        ));
                    Navigator.push(
                      context,
                      SlideFadeRoute(page: const MediaCollectionScreen()),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Open Evidence Locker'),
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
