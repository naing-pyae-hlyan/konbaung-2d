import 'package:shwebo2d_v2/core_exp.dart';

class PodiumBlock extends StatelessWidget {
  final double width;
  final double height;
  final double depth;
  final Color color;
  final String label;
  final int? rank;

  const PodiumBlock({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.label,
    this.depth = 20,
    this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final totalHeight = height + depth;
    final labelColor = _darken(color, 01.30);

    return SizedBox(
      width: width,
      height: totalHeight + 54 + 24,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 54),
            child: CustomPaint(
              painter: _PodiumPainter(color: color, depth: depth),
              child: Container(
                width: width,
                padding: EdgeInsets.only(top: depth),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // if (rank != null) ...[
                    //   Text(
                    //     _rankLabel(rank!),
                    //     style: TextStyle(
                    //       color: labelColor.withValues(alpha: 0.72),
                    //       fontSize: 13,
                    //       fontWeight: FontWeight.bold,
                    //       letterSpacing: 2,
                    //     ),
                    //   ),
                    //   const SizedBox(height: 2),
                    // ],
                    // leadingAssetImage(
                    //   "assets/icons/badge$rank.png",
                    //   size: Size(width * 0.45, width * 0.45),
                    // ),
                    // Text(
                    //   label,
                    //   textAlign: TextAlign.center,
                    //   maxLines: 2,
                    //   overflow: TextOverflow.ellipsis,
                    //   style: TextStyle(
                    //     color: labelColor,
                    //     fontSize: 22,
                    //     fontWeight: FontWeight.w800,
                    //     letterSpacing: 0.5,
                    //     height: 1.15,
                    //     shadows: [
                    //       Shadow(
                    //         color: Colors.white.withValues(alpha: 0.86),
                    //         offset: const Offset(0, 1),
                    //         blurRadius: 1,
                    //       ),
                    //       Shadow(
                    //         color: color.withValues(alpha: 0.20),
                    //         offset: const Offset(0, 3),
                    //         blurRadius: 8,
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ),

          CircularProfile(url: "", size: 64, radius: 12),
        ],
      ),
    );
  }

  String _rankLabel(int rank) {
    switch (rank) {
      case 1:
        return '1ST';
      case 2:
        return '2ND';
      case 3:
        return '3RD';
      default:
        return '${rank}TH';
    }
  }
}

class _PodiumPainter extends CustomPainter {
  final Color color;
  final double depth;

  _PodiumPainter({required this.color, required this.depth});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final frontHeight = size.height - depth;

    // --- Drop shadow ---
    final shadowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..color = Colors.black.withValues(alpha: 0.5);

    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, depth + 6, w - 8, frontHeight - 2),
      const Radius.circular(4),
    );
    // canvas.drawRRect(shadowRect, shadowPaint);

    // --- Front face ---
    final frontRect = Rect.fromLTWH(0, depth, w, frontHeight + 4);
    final frontPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xffD62828),
          Color(0xffA4161A),
          Color(0xff6A040F),
          //
        ],
        stops: const [0.0, 0.46, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(frontRect);

    final frontRRect = RRect.fromRectAndRadius(
      frontRect,
      const Radius.circular(12),
    );
    canvas.drawRRect(frontRRect, frontPaint);
    // _drawTransparentPhotoPattern(canvas, frontRRect, frontRect);

    final glassTintPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.5),
          color.withValues(alpha: 0.1),
          Colors.white.withValues(alpha: 0.1),
        ],
        stops: const [0.0, 0.52, 0.75],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(frontRect);
    canvas.drawRRect(frontRRect, glassTintPaint);

    const r = 4.0;
    final topPath = Path()
      ..moveTo(4, depth)
      ..lineTo(depth - r, r)
      ..quadraticBezierTo(depth, 0, depth + r, 0)
      ..lineTo(w - depth - r, 0)
      ..quadraticBezierTo(w - depth, 0, w - 4, depth)
      ..close();
    final topPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.grey.withValues(alpha: 0.07),
          Colors.grey.withValues(alpha: 0.07),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(topPath.getBounds());

    canvas.drawPath(topPath, topPaint);

    // --- Outlines ---
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _darken(color, 0.075).withValues(alpha: 0.15);
    final innerStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
      ..color = Colors.white.withValues(alpha: 0.73);

    canvas.drawRRect(frontRRect, outlinePaint);
    canvas.drawRRect(frontRRect.deflate(1), innerStrokePaint);
    canvas.drawPath(topPath, outlinePaint);
  }

  void _drawTransparentPhotoPattern(
    Canvas canvas,
    RRect frontRRect,
    Rect frontRect,
  ) {
    const cellSize = 12.0;
    final checkerPaint = Paint();

    canvas.save();
    canvas.clipRRect(frontRRect);

    for (double y = frontRect.top; y < frontRect.bottom; y += cellSize) {
      final row = ((y - frontRect.top) / cellSize).floor();

      for (double x = frontRect.left; x < frontRect.right; x += cellSize) {
        final column = ((x - frontRect.left) / cellSize).floor();
        final isLightCell = (row + column).isEven;

        checkerPaint.color = isLightCell
            ? Colors.white
            : lightBlueBackgroundColor;
        // _lighten(color, 0.1).withValues(alpha: 0.13);
        canvas.drawRect(
          Rect.fromLTWH(x, y, cellSize, cellSize).intersect(frontRect),
          checkerPaint,
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PodiumPainter old) {
    return old.color != color || old.depth != depth;
  }
}

Color _lighten(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
      .withSaturation((hsl.saturation - amount * 0.15).clamp(0.0, 1.0))
      .toColor();
}

Color _darken(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}
