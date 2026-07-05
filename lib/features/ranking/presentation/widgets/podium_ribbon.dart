import 'package:shwebo2d_v2/core_exp.dart';

class PodiumRibbon extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final String label;
  final int? rank;
  const PodiumRibbon({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.label,
    this.rank,
  });

  Color get _rankColor => rank == 1
      ? goldColor
      : rank == 2
      ? silverColor
      : bronzeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PodiumPainter(color: color),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              verticalHeight4,
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Icon(Bootstrap.award, color: _rankColor, size: width * 0.75),
                  headerText(
                    "$rank",
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    textColor: _rankColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodiumPainter extends CustomPainter {
  final Color color;
  _PodiumPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = (w / 100).clamp(1.0, 10.0);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(w / 2, h + r * 20)
      ..lineTo(0, h)
      ..close();

    // Layer (1) Ruby Red Gradient
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xffD62828), Color(0xffA4161A), Color(0xff6A040F)],
      ).createShader(Rect.fromLTWH(0, 0, w, h + r * 20));
    canvas.drawPath(path, fillPaint);

    // Layer (2) Gold Border
    final borderPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xffFFF6B7),
          Color(0xffFFD54F),
          Color(0xffC69214),
          Color(0xffFFF6B7),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, borderPaint);

    // Layer (3) Inner Gold Line Border နှစ်ထပ်ဆို Premium ဆန်လာပါတယ်။
    canvas.drawPath(
      path.shift(const Offset(0.8, 0.8)),
      Paint()
        ..color = const Color(0xffFFE082).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Layer (4) Top Highlight. ဖဲသားလို Shine ဖြစ်အောင်
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, 8, w - 16, h * 0.25),
        const Radius.circular(12),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    //Layer (5) Shadow. Ribbon ကို Float ဖြစ်အောင်
    canvas.drawShadow(path, Colors.black87, 10, true);

    // Layer (6) Ornament. ထိပ်မှာ Gold Line တစ်ကြောင်း
    canvas.drawLine(
      Offset(15, 10),
      Offset(w - 15, 10),
      Paint()
        ..color = const Color(0xffFFD700)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _PodiumPainter old) {
    return old.color != color;
  }
}
