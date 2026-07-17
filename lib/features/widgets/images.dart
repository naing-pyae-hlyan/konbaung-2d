import 'package:cached_network_image/cached_network_image.dart';
import 'package:shwebo2d_v2/core_exp.dart';

const _bankLogoAssets = {
  'wave_pay.png': 'assets/images/bank_logo/wave_pay.png',
  'kbz_pay.png': 'assets/images/bank_logo/kbz_pay.png',
  'aya_pay.png': 'assets/images/bank_logo/aya_pay.png',
};

/// Resolves CORS-blocked `shwebo2d.com/download/bank_logo/*` URLs to bundled assets.
String? bankLogoAssetPath(String? imageUrl) {
  if (imageUrl == null || imageUrl.isEmpty) return null;
  if (!imageUrl.toLowerCase().contains('bank_logo')) return null;
  final fileName = Uri.tryParse(imageUrl)?.pathSegments.lastOrNull;
  return fileName == null ? null : _bankLogoAssets[fileName];
}

Widget networkImage(
  BuildContext context, {
  required String? imageUrl,
  Size size = const Size(48.0, 48.0),
  bool needLoading = true,
  double radius = defaultRadius,
  Widget? errWidget,
}) {
  final assetPath = bankLogoAssetPath(imageUrl);
  if (assetPath != null) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        assetPath,
        width: size.width,
        height: size.height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            errWidget ?? Icon(Bootstrap.person, size: size.width),
      ),
    );
  }

  return imageUrl == null || imageUrl.isEmpty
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
}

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
