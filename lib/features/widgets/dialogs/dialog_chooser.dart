import "package:shwebo2d_v2/core_exp.dart";

class ChooserDialog {
  static void show(
    BuildContext context, {
    Key? key,
    required String title,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    BaseDialog.show(
      context,
      title: title,
      child: Card(
        key: key,
        clipBehavior: Clip.antiAlias,
        child: Builder(
          builder: (context) => Column(
            children: [
              for (var index = 0; index < itemCount; index++) ...[
                if (index > 0) const MyDivider(),
                itemBuilder(context, index),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
