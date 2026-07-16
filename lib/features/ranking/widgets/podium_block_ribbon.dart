import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';

class PodiumBlockRibbon extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final String label;
  final int rank;
  final double depth;
  final WinnerData winner;
  const PodiumBlockRibbon({
    super.key,
    required this.winner,
    required this.width,
    required this.height,
    required this.color,
    required this.label,
    this.depth = 24,
    required this.rank,
  });

  Color get _rankColor => rank == 1
      ? goldColor
      : rank == 2
      ? silverColor
      : bronzeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height + 54 + 32,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: width,
            padding: const EdgeInsets.only(top: 54),
            child: CustomPaint(
              painter: _PodiumPainter(color: color, depth: depth),
              child: Container(
                // color: Colors.black,
                padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    leadingAssetImage(
                      "assets/icons/badge$rank.png",
                      size: rank == 1 ? const Size(62, 62) : const Size(52, 52),
                    ),
                    verticalHeight2,
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (winner.name?.isNotEmpty == true)
                            headerText(
                              CommonUtils.takeFirstName(winner.name),
                              textColor: Colors.white,
                              fontWeight: FontWeight.w500,
                              maxLine: 1,
                            ),
                          normalText(
                            winner.phone,
                            textColor: scaffoldBackgroundColor,
                            maxLine: 1,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Flexible(
                                child: headerText(
                                  winner.amount.toCurrencyFormat(),
                                  textColor: Colors.amber,
                                  maxLine: 1,
                                ),
                              ),
                              horizontalWidth2,
                              const Icon(
                                IonIcons.diamond,
                                size: 14,
                                color: Colors.amber,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CircularProfile(url: winner.profileUrl, size: 64, radius: 12),
        ],
      ),
    );
  }
}

class _PodiumPainter extends CustomPainter {
  final Color color;
  final double depth;
  _PodiumPainter({required this.color, required this.depth});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = (w / 100).clamp(1.0, 10.0);

    // --- Drop shadow ---
    final shadowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..color = Colors.black54.withValues(alpha: 0.5);

    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, depth + 6, w - 8, h + 8),
      const Radius.circular(4),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    final frontRect = Rect.fromLTWH(0, depth, w, h);
    final frontPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          rubyColor3,
          rubyColor2,
          rubyColor1,
          //
        ],
        stops: const [0.0, 0.46, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(frontRect);

    final frontRRect = RRect.fromRectAndRadius(
      frontRect,
      const Radius.circular(12),
    );
    canvas.drawRRect(frontRRect, frontPaint);

    // Layer (2) Gold Border
    final borderPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xffFFF6B7),
          Color(0xffC69214),
          Color(0xffFFD54F),
          Color.fromARGB(255, 159, 146, 49),
        ],

        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(frontRRect, borderPaint);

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
          Color(0xffFFF6B7),
          Color(0xffFFD54F),
          Color(0xffC69214),
          Color(0xffFFF6B7),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(topPath.getBounds());
    canvas.drawPath(topPath, topPaint);
  }

  @override
  bool shouldRepaint(covariant _PodiumPainter old) {
    return old.color != color;
  }
}
