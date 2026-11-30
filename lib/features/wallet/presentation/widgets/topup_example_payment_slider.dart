import 'package:carousel_slider/carousel_slider.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class TopupExamplePaymentSlider extends StatelessWidget {
  const TopupExamplePaymentSlider({super.key, required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final examples = paymentToExamplePhtos(payment);
    if (examples.isEmpty) return emptyUI;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          headerText(
            'လုပ်ငန်းစဉ်နံပါတ် နမူနာ',
            fontSize: AppFontSize.label,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CarouselSlider.builder(
              itemCount: examples.length,
              options: CarouselOptions(
                aspectRatio: 573 / 283,
                viewportFraction: 1,
                autoPlay: examples.length > 1,
                autoPlayInterval: const Duration(milliseconds: 2500),
              ),
              itemBuilder: (_, index, _) =>
                  Image.asset(examples[index], fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }
}
