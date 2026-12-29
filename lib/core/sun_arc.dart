import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import 'motion.dart';
import 'theme.dart';

/// Where on the arc a complaint in this status sits.
double statusProgress(Status status) => switch (status) {
  Status.open => .16,
  Status.inProgress => .5,
  Status.resolved || Status.closed => 1,
  Status.rejected => .16,
};

/// The app's signature: a sun travelling along an arc. It animates from the
/// horizon on first build, and between positions after that.
class SunArc extends StatelessWidget {
  const SunArc({
    super.key,
    required this.progress,
    required this.color,
    required this.track,
    this.stroke = 3,
    this.sunRadius = 7,
    this.halo = true,
    this.duration = const Duration(milliseconds: 1300),
    this.child,
  });

  final double progress;
  final Color color;
  final Color track;
  final double stroke;
  final double sunRadius;
  final bool halo;
  final Duration duration;
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: progress.clamp(0, 1).toDouble()),
    duration: reduceMotion(context) ? Duration.zero : duration,
    curve: Curves.easeInOutCubic,
    child: child,
    builder: (_, t, child) => CustomPaint(
      painter: _ArcPainter(
        t: t,
        color: color,
        track: track,
        stroke: stroke,
        sunRadius: sunRadius,
        halo: halo,
      ),
      child: child,
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.t,
    required this.color,
    required this.track,
    required this.stroke,
    required this.sunRadius,
    required this.halo,
  });

  final double t;
  final Color color;
  final Color track;
  final double stroke;
  final double sunRadius;
  final bool halo;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = sunRadius * (halo ? 2.4 : 1.2);
    final rect = Rect.fromLTRB(
      pad,
      pad,
      size.width - pad,
      pad + (size.height - pad * 2) * 2,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, math.pi, math.pi, false, line..color = track)
      ..drawArc(rect, math.pi, math.pi * t, false, line..color = color);

    final angle = math.pi + math.pi * t;
    final centre = Offset(
      rect.center.dx + rect.width / 2 * math.cos(angle),
      rect.center.dy + rect.height / 2 * math.sin(angle),
    );
    if (halo) {
      canvas
        ..drawCircle(
          centre,
          sunRadius * 2.3,
          Paint()..color = color.withValues(alpha: .14),
        )
        ..drawCircle(
          centre,
          sunRadius * 1.6,
          Paint()..color = color.withValues(alpha: .22),
        );
    }
    canvas.drawCircle(centre, sunRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.t != t || old.color != color || old.track != track;
}

/// Sky colours for the hour, all dark enough for white text.
class Sky {
  const Sky(this.top, this.bottom, this.body, this.progress);

  final Color top;
  final Color bottom;

  /// Colour of the sun, or the moon at night.
  final Color body;
  final double progress;

  static const _sun = Color(0xFFFFC445);

  factory Sky.at(DateTime now) {
    final h = now.hour + now.minute / 60;
    if (h >= 6 && h < 18.5) {
      final p = (h - 6) / 12.5;
      if (h < 8) {
        return Sky(const Color(0xFF1D3F5E), const Color(0xFF9A5A4C), _sun, p);
      }
      if (h < 16.5) {
        return Sky(const Color(0xFF0E5166), const Color(0xFF25798A), _sun, p);
      }
      return Sky(const Color(0xFF33325C), const Color(0xFFA3553F), _sun, p);
    }
    final sinceDusk = h >= 18.5 ? h - 18.5 : h + 5.5;
    return Sky(
      const Color(0xFF0A1B2B),
      const Color(0xFF1E3D52),
      const Color(0xFFDCE8EE),
      sinceDusk / 11.5,
    );
  }

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  );
}

/// Small arc used on cards, coloured by status.
class StatusArc extends StatelessWidget {
  const StatusArc({
    super.key,
    required this.status,
    required this.color,
    this.width = 64,
  });

  final Status status;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * .62,
    child: SunArc(
      progress: statusProgress(status),
      color: color,
      track: context.palette.line,
      stroke: width / 24,
      sunRadius: width / 13,
    ),
  );
}
