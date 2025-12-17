import 'package:shwebo2d_v2/core_exp.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Image.asset(
        'assets/icons/icon.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}


