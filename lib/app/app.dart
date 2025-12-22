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
            child: Material(
              color: scaffoldBackgroundColor,
              surfaceTintColor: scaffoldBackgroundColor,
              child: SafeArea(
                top: false,
                left: false,
                right: false,
                child: MaterialApp(
                  title: 'ShweBo2D',
                  navigatorKey: navigatorKey,
                  debugShowCheckedModeBanner: false,
                  color: scaffoldBackgroundColor,
                  theme: ThemeData(
                    useMaterial3: true,
                    fontFamily: 'Pyidaungsu',
                    colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
                    primaryColor: primaryColor,
                    scaffoldBackgroundColor: scaffoldBackgroundColor,
                    appBarTheme: AppBarTheme(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    floatingActionButtonTheme: FloatingActionButtonThemeData(
                      backgroundColor: primaryColor,
                    ),
                    elevatedButtonTheme: ElevatedButtonThemeData(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                    ),
                  ),
                  home: const SplashScreen(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
