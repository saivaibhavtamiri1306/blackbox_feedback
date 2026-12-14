import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/routing/slide_page_route.dart';
import '../../../core/theme/blackbox_theme.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import 'thank_you_screen.dart';
import 'widgets/screenshot_annotator.dart';

class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({super.key});

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  int _selectedIndex = 0;

  bool _isVideo(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.mkv');
  }

  Future<void> _pickAndMaybeAnnotate({
    required bool isVideo,
    required ImageSource source,
  }) async {
    final picker = ImagePicker();
    final XFile? file = isVideo
        ? await picker.pickVideo(
            source: source,
            maxDuration: const Duration(seconds: 60),
          )
        : await picker.pickImage(source: source, imageQuality: 90);

    if (file == null || !mounted) return;

    String finalPath = file.path;
    if (!isVideo) {
      final annotated = await Navigator.push<String>(
        context,
        SlideFadeRoute(page: ScreenshotAnnotatorScreen(imagePath: file.path)),
      );
      if (annotated != null) {
        finalPath = annotated;
      }
    }

    if (!mounted) return;
    HapticFeedback.selectionClick();
    final currentLen = context.read<FeedbackBloc>().state.tempMediaPaths.length;
    context.read<FeedbackBloc>().add(AddMediaFile(finalPath));
    setState(() => _selectedIndex = currentLen);
  }

  Future<void> _reAnnotate(String currentPath) async {
    final annotated = await Navigator.push<String>(
      context,
      SlideFadeRoute(page: ScreenshotAnnotatorScreen(imagePath: currentPath)),
    );
    if (annotated != null && mounted) {
      context.read<FeedbackBloc>().add(RemoveMediaFile(currentPath));
      context.read<FeedbackBloc>().add(AddMediaFile(annotated));
    }
  }

  void _openAttachSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: BlackboxColors.carbon,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: BlackboxColors.steelBorder),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.edit_note_rounded,
                  color: BlackboxColors.signalOrange,
                ),
                title: const Text('Screenshot from Gallery (+ Markup)'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndMaybeAnnotate(
                    isVideo: false,
                    source: ImageSource.gallery,
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: BlackboxColors.bone,
                ),
                title: const Text('Capture Photo (+ Markup)'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndMaybeAnnotate(
                    isVideo: false,
                    source: ImageSource.camera,
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.videocam_outlined,
                  color: BlackboxColors.bone,
                ),
                title: const Text('Attach Screen Recording / Video'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndMaybeAnnotate(
                    isVideo: true,
                    source: ImageSource.gallery,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listener: (context, state) {
        if (state.status == FeedbackStatus.submitted) {
          HapticFeedback.heavyImpact();
          Navigator.pushAndRemoveUntil(
            context,
            SlideFadeRoute(
              page: ThankYouScreen(
                bugTitle: state.bugTitle,
                mediaCount: state.tempMediaPaths.length,
              ),
            ),
            (route) => false,
          );
        } else if (state.status == FeedbackStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to commit log'),
              backgroundColor: BlackboxColors.signalOrange,
            ),
          );
        }
      },
      builder: (context, state) {
        final submitting = state.status == FeedbackStatus.submitting;
        final files = state.tempMediaPaths;
        final safeIndex =
            files.isEmpty ? 0 : _selectedIndex.clamp(0, files.length - 1);
        final activePath = files.isEmpty ? null : files[safeIndex];

        return Scaffold(
          body: DotMatrixBackground(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          'BLACKBOX // 03 OF 03',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: BlackboxColors.signalOrange
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: BlackboxColors.signalOrange
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            '● MARKUP MODE',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: BlackboxColors.signalOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Pinpoint the bug.',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.9,
                      ),
                    ).animate().fadeIn(),
                    const SizedBox(height: 6),
                    const Text(
                      'Draw directly on screenshots before committing to Downloads/FeedbackApp.',
                      style: TextStyle(
                        color: BlackboxColors.ash,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: BlackboxColors.carbon,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BlackboxColors.steelBorder),
                        ),
                        child: activePath == null
                            ? InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: submitting ? null : _openAttachSheet,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: BlackboxColors.obsidian,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: BlackboxColors.steelBorder,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        color: BlackboxColors.signalOrange,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Attach screenshot or screen recording',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'AUTO-OPENS MARKUP CANVAS FOR IMAGES',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 10,
                                        color: BlackboxColors.ash,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(19),
                                    child: _isVideo(activePath)
                                        ? const Center(
                                            child: Icon(
                                              Icons.play_circle_fill_rounded,
                                              size: 56,
                                              color: BlackboxColors.bone,
                                            ),
                                          )
                                        : Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Image.file(
                                              File(activePath),
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                  ),
                                  if (!_isVideo(activePath))
                                    Positioned(
                                      right: 12,
                                      bottom: 12,
                                      child: FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              BlackboxColors.obsidian,
                                          foregroundColor:
                                              BlackboxColors.signalOrange,
                                          side: const BorderSide(
                                            color: BlackboxColors.steelBorder,
                                          ),
                                        ),
                                        onPressed: () =>
                                            _reAnnotate(activePath),
                                        icon: const Icon(
                                          Icons.edit_rounded,
                                          size: 16,
                                        ),
                                        label: Text(
                                          'MARKUP',
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'EVIDENCE LOCKER // ATTACHMENTS (${files.length})',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        color: BlackboxColors.ash,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 68,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: files.length + 1,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          if (index == files.length) {
                            return InkWell(
                              onTap: submitting ? null : _openAttachSheet,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 68,
                                decoration: BoxDecoration(
                                  color: BlackboxColors.carbon,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: BlackboxColors.steelBorder,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '+ ADD',
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 10.5,
                                      color: BlackboxColors.ash,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }

                          final path = files[index];
                          final selected = index == safeIndex;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIndex = index),
                            child: Stack(
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? BlackboxColors.signalOrange
                                          : BlackboxColors.steelBorder,
                                      width: selected ? 1.8 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: _isVideo(path)
                                        ? Container(
                                            color: BlackboxColors.obsidian,
                                            child: const Icon(
                                              Icons.play_arrow_rounded,
                                              color: BlackboxColors.bone,
                                            ),
                                          )
                                        : Image.file(
                                            File(path),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                Positioned(
                                  top: 3,
                                  right: 3,
                                  child: GestureDetector(
                                    onTap: () => context
                                        .read<FeedbackBloc>()
                                        .add(RemoveMediaFile(path)),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.black87,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BlackboxColors.signalOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: submitting
                          ? null
                          : () => context
                              .read<FeedbackBloc>()
                              .add(const SubmitFeedback()),
                      child: submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              files.isEmpty
                                  ? 'Commit Flight Log (No Media) →'
                                  : 'Commit Flight Log (${files.length} Files) →',
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
