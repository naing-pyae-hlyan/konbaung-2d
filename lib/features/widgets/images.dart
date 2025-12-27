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
        child: Image.network(
          imageUrl,
          width: size.width,
          height: size.height,
          fit: BoxFit.cover,
          loadingBuilder: needLoading
              ? (context, child, loading) {
                  if (loading == null) return child;
                  return CircularProgressIndicator(
                    value: loading.expectedTotalBytes != null
                        ? loading.cumulativeBytesLoaded /
                              loading.expectedTotalBytes!
                        : null,
                  );
                }
              : null,
          errorBuilder: (context, error, stackTrace) {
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
