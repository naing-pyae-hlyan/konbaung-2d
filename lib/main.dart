import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'core_exp.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // TODO: update firebase
  // firebase: start
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // await FCMUtils.configure();
  // firebase: end

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    GlobalLoaderOverlay(
      overlayColor: Colors.transparent,
      overlayWidgetBuilder: (_) => Material(
        color: Colors.black12,
        child: Center(child: SpinKitRipple(color: primaryColor, size: 150)),
      ),
      child: const MainApp(),
    ),
  );
}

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
    return GestureDetector(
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
            debugShowCheckedModeBanner: false,
            title: 'ShweBo2D',
            navigatorKey: navigatorKey,
            theme: ThemeData(
              fontFamily: 'Pyidaungsu',
              colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
              primaryColor: primaryColor,
              scaffoldBackgroundColor: scaffoldBgColor,
              appBarTheme: AppBarTheme(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                backgroundColor: primaryColor,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              ),
            ),
            home: Scaffold(
              appBar: AppBar(title: headerText("Shwebo2D")),
              body: Center(child: normalText("မင်္ဂလာရှိပါစေ")),
            ),
          ),
        ),
      ),
    );
  }
}
