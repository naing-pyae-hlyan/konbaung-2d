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
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            verticalHeight8,
            headerText(title, textAlign: TextAlign.center, fontSize: 15),
            verticalHeight12,
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: context.height - 300),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: itemCount,
                itemBuilder: itemBuilder,
                separatorBuilder: (BuildContext context, int index) {
                  return MyDivider();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
