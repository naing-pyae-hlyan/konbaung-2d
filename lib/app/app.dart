import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      overlayColor: Colors.transparent,
      overlayWidgetBuilder: (_) => Material(
        color: Colors.black12,
        child: Center(child: SpinKitRipple(color: primaryColor, size: 150)),
      ),
      child: GestureDetector(
        onTap: () {
          FocusScopeNode currentFocus = FocusScope.of(context);
          if (!currentFocus.hasPrimaryFocus &&
              currentFocus.focusedChild != null) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: kIsWeb ? defaultMaxWidth : double.infinity,
            ),
            child: MaterialApp(
              title: appName,
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              color: scaffoldBackgroundColor,
              theme: AppTheme.light,
              home: const SplashScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
