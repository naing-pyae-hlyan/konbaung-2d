import 'package:cached_network_image/cached_network_image.dart';
import 'package:shwebo2d_v2/core_exp.dart';

Widget networkImage(
  BuildContext context, {
  required String? imageUrl,
  Size size = const Size(48.0, 48.0),
  bool needLoading = true,
  double radius = defaultRadius,
  Widget? errWidget,
}) => imageUrl == null || imageUrl.isEmpty
    ? errWidget ?? Icon(Bootstrap.person)
    : ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: size.width,
          height: size.height,
          fit: BoxFit.cover,
          progressIndicatorBuilder: needLoading
              ? (context, url, progress) => CircularProgressIndicator(
                  value: progress.progress,
                )
              : null,
          errorWidget: (context, url, error) {
            return errWidget ?? Icon(Bootstrap.person, size: size.width);
          },
        ),
      );

Widget leadingAssetImage(
  String image, {
  Size size = const Size(48.0, 48.0),
  Color? color,
}) => Image.asset(
  image,
  width: size.width,
  height: size.height,
  color: color,
  fit: BoxFit.contain,
);
