import 'package:carousel_slider/carousel_slider.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class TopupExamplePaymentSlider extends StatelessWidget {
  final String? paymentType;
  const TopupExamplePaymentSlider({super.key, required this.paymentType});

  @override
  Widget build(BuildContext context) {
    final List<String> examples = [];
    final parsedType = paymentType?.toString().toLowerCase() ?? "";
    if (parsedType.contains("kbz")) {
      examples.addAll(kPayExample);
    } else if (parsedType.contains("wave")) {
      examples.addAll(wavePayExample);
    }
    if (examples.isEmpty) return emptyUI;
    return MyCard(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: CarouselSlider.builder(
          itemCount: examples.length,
          options: CarouselOptions(
            aspectRatio: 573 / 283,
            viewportFraction: 1,
            autoPlay: examples.length > 1,
            autoPlayInterval: Duration(milliseconds: 2500),
          ),
          itemBuilder: (_, i, _) => ClipRRect(
            borderRadius: BorderRadius.circular(defaultRadius),
            child: Image.asset(examples[i], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
