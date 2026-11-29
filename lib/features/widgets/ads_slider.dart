import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class AdsSlider extends StatefulWidget {
  const AdsSlider({super.key});

  @override
  State<AdsSlider> createState() => _AdsSliderState();
}

class _AdsSliderState extends State<AdsSlider> {
  Future<List<AdsPhotos>> _fetchSliders() async {
    return context.read<AuthCubit>().loginData?.adsPhotos ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _fetchSliders(),
      builder: (_, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return emptyUI;
        }
        final List<AdsPhotos> photos = snapshot.data ?? [];
        if (photos.isNotEmpty) {
          return MyCard(
            margin: const EdgeInsets.only(bottom: 12),
            radius: 12,
            elevation: 0,
            side: const BorderSide(color: cardBorderColor),
            clipBehavior: Clip.antiAlias,
            child: CarouselSlider.builder(
              itemCount: photos.length,
              options: CarouselOptions(
                aspectRatio: 16 / 7,
                viewportFraction: 1,
                autoPlay: snapshot.data!.length > 1 ? true : false,
                autoPlayInterval: Duration(milliseconds: 5000),
              ),
              itemBuilder: (_, index, _) {
                return CachedNetworkImage(
                  imageUrl: photos[index].url!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorWidget: (_, _, _) => Center(child: normalText("Error")),
                );
              },
            ),
          );
        }

        return emptyUI;
      },
    );
  }
}
