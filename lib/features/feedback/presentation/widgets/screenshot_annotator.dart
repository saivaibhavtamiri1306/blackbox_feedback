import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/blackbox_theme.dart';

class _Stroke {
  final List<Offset> points;
  final Color color;
  final double width;
  _Stroke(this.points, this.color, this.width);
}

class ScreenshotAnnotatorScreen extends StatefulWidget {
  final String imagePath;
  const ScreenshotAnnotatorScreen({super.key, required this.imagePath});

  @override
  State<ScreenshotAnnotatorScreen> createState() =>
      _ScreenshotAnnotatorScreenState();
}

class _ScreenshotAnnotatorScreenState extends State<ScreenshotAnnotatorScreen> {
  final GlobalKey _repaintKey = GlobalKey();
  final List<_Stroke> _strokes = [];
  bool _highlighterMode = false;
  bool _saving = false;

  void _startStroke(Offset pos) {
    setState(() {
      _strokes.add(_Stroke(
        [pos],
        _highlighterMode
            ? BlackboxColors.signalOrange.withValues(alpha: 0.35)
            : BlackboxColors.signalOrange,
        _highlighterMode ? 18.0 : 4.5,
      ));
    });
  }

  void _appendPoint(Offset pos) {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.points.add(pos));
  }

  Future<void> _flattenAndSave() async {
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    try {
      final boundary = _repaintKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      final tempDir = await getTemporaryDirectory();
      final outPath =
          '${tempDir.path}/bbx_annotated_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(outPath);
      await file.writeAsBytes(byteData!.buffer.asUint8List(), flush: true);

      if (mounted) Navigator.pop(context, outPath);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackboxColors.obsidian,
      appBar: AppBar(
        backgroundColor: BlackboxColors.obsidian,
        title: Text(
          'MARKUP // PINPOINT BUG',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            letterSpacing: 1.4,
            color: BlackboxColors.signalOrange,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Undo stroke',
            onPressed: _strokes.isEmpty
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    setState(() => _strokes.removeLast());
                  },
            icon: const Icon(Icons.undo_rounded),
          ),
        ],
      ),
      body: DotMatrixBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: RepaintBoundary(
                        key: _repaintKey,
                        child: GestureDetector(
                          onPanStart: (d) => _startStroke(d.localPosition),
                          onPanUpdate: (d) => _appendPoint(d.localPosition),
                          child: Stack(
                            fit: StackFit.passthrough,
                            children: [
                              Image.file(
                                File(widget.imagePath),
                                fit: BoxFit.contain,
                              ),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _MarkupPainter(_strokes),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: BlackboxColors.carbon,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: BlackboxColors.steelBorder),
                ),
                child: Row(
                  children: [
                    _DockButton(
                      icon: Icons.edit_rounded,
                      active: !_highlighterMode,
                      onTap: () => setState(() => _highlighterMode = false),
                    ),
                    const SizedBox(width: 8),
                    _DockButton(
                      icon: Icons.brush_rounded,
                      active: _highlighterMode,
                      onTap: () => setState(() => _highlighterMode = true),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BlackboxColors.signalOrange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(148, 44),
                      ),
                      onPressed: _saving ? null : _flattenAndSave,
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Markup'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _DockButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active
              ? BlackboxColors.signalOrange.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? BlackboxColors.signalOrange
                : BlackboxColors.steelBorder,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? BlackboxColors.signalOrange : BlackboxColors.ash,
        ),
      ),
    );
  }
}

class _MarkupPainter extends CustomPainter {
  final List<_Stroke> strokes;
  _MarkupPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (int i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MarkupPainter oldDelegate) => true;
}
