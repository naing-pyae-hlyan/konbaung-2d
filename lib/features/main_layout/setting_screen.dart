import 'package:shwebo2d_v2/core_exp.dart';

class MainSettingScreen extends StatefulWidget {
  const MainSettingScreen({super.key});

  @override
  State<MainSettingScreen> createState() => _MainSettingScreenState();
}

class _MainSettingScreenState extends State<MainSettingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ActionButton(
            onPressed: () {
              UiUxUtils.logOut(context);
            },
            label: "Logout",
          ),
        ],
      ),
    );
  }
}
