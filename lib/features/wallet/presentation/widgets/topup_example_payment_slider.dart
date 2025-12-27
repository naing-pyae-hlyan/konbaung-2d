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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultRadius),
        color: Colors.white,
        border: Border.all(color: purpleBackgroundColor),
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerText("$paymentType ငွေလွှဲနည်း လမ်းညွှန်"),
          const MyDivider(),
          verticalHeight8,
          CarouselSlider.builder(
            itemCount: examples.length,
            options: CarouselOptions(
              aspectRatio: 573 / 283,
              viewportFraction: 1,
              autoPlay: examples.length > 1,
              autoPlayInterval: Duration(milliseconds: 2500),
            ),
            itemBuilder: (_, i, _) =>
                Image.asset(examples[i], fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}
